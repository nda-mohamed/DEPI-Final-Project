import 'package:depi_final_project/core/app_color/app_color.dart';
import 'package:depi_final_project/core/app_spacing/app_spacing.dart';
import 'package:depi_final_project/core/theme/app_text_styles.dart';
import 'package:depi_final_project/core/widgets/buttons/circle_icon_button.dart';
import 'package:depi_final_project/data/learning/learning_language.dart';
import 'package:depi_final_project/data/learning/learning_language_cubit.dart';
import 'package:depi_final_project/data/models/chat_history.dart';
import 'package:depi_final_project/data/models/chat_message.dart';
import 'package:depi_final_project/data/models/scenario.dart';
import 'package:depi_final_project/data/progress/progress_store.dart';
import 'package:depi_final_project/ui/home_screen/taps/learn_tap/chat/chat_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../../../../../data/firebase_ai/ai_tutor_service.dart';
import 'widgets/pulsing_avatar.dart';

class VoiceCallScreen extends StatefulWidget {
  const VoiceCallScreen({
    super.key,
    required this.scenario,
    this.chatId,
    this.messages,
  });

  final Scenario scenario;

  /// The chat this call belongs to (null starts a new one).
  final String? chatId;

  /// The chat's messages. The call adds to this same list.
  final List<ChatMessage>? messages;

  @override
  State<VoiceCallScreen> createState() => _VoiceCallScreenState();
}

class _VoiceCallScreenState extends State<VoiceCallScreen> {
  final _speech = stt.SpeechToText();
  final _tts = FlutterTts();
  late final String _lang;
  AiTutorService? _tutor;
  late final String _chatId;
  late final List<ChatMessage> _messages;

  bool _available = false;
  bool _listening = false;
  bool _thinking = true;

  // For the practice history.
  final DateTime _startedAt = DateTime.now();
  int _turns = 0; // times the learner answered
  String _transcript = '';
  String _reply = '';
  String? _tip;

  // Used only when the AI is unavailable (no internet, quota, service off).
  static const _fallbackOpen = {
    'es': '¡Hola! ¿Qué te gustaría hacer hoy?',
    'en': 'Hello! What would you like to do today?',
    'fr': "Bonjour ! Que voudrais-tu faire aujourd'hui ?",
  };
  static const _fallbackReply = {
    'es': '¡Muy bien! ¿Puedes contarme un poco más?',
    'en': 'Very good! Can you tell me a little more?',
    'fr': "Très bien ! Peux-tu m'en dire un peu plus ?",
  };

  @override
  void initState() {
    super.initState();
    _lang = context.read<LearningLanguageCubit>().state;
    _chatId = widget.chatId ??
        DateTime.now().microsecondsSinceEpoch.toString();
    _messages = widget.messages ?? [];
    _initializeSpeech();
    // context.locale can't be read in initState, so start after the first frame.
    WidgetsBinding.instance.addPostFrameCallback((_) => _boot());
  }

  Future<void> _boot() async {
    if (!mounted) return;
    try {
      _tutor = AiTutorService(
        languageName: languageNameKey(_lang).replaceFirst('language', ''),
        // Tips in Fusha, not a dialect, when the app is in Arabic.
        uiLanguageName: context.locale.languageCode == 'ar'
            ? 'Modern Standard Arabic (الفصحى, no dialect)'
            : 'English',
        tutorName: tutorNameFor(_lang),
        scenario: widget.scenario,
        openingMessages: _messages,
      );
    } catch (_) {
      _tutor = null;
    }
    // Continuing a chat: show its last line instead of greeting again.
    final last = _messages.where((m) => m.type == MessageType.tutor);
    if (last.isNotEmpty) {
      setState(() {
        _reply = last.last.text;
        _thinking = false;
      });
      await _speak(_reply);
      return;
    }
    TutorReply r;
    try {
      if (_tutor == null) throw StateError('AI tutor not available');
      r = await _tutor!.start();
    } catch (_) {
      r = TutorReply(reply: _fallbackOpen[_lang] ?? _fallbackOpen['es']!);
    }
    _messages.add(ChatMessage(type: MessageType.tutor, text: r.reply));
    if (!mounted) return;
    setState(() {
      _reply = r.reply;
      _tip = null;
      _thinking = false;
    });
    await _speak(r.reply);
  }

  Future<void> _initializeSpeech() async {
    _available = await _speech.initialize();
    // SpeechToText is shared by the whole app and ignores new callbacks after
    // the first initialize, so set them for this screen every time.
    _speech.statusListener = _onSpeechStatus;
    _speech.errorListener = (error) {
      debugPrint('SPEECH ERROR: ${error.errorMsg}');
      _finishListening();
    };
    if (mounted) setState(() {});
  }

  Future<void> _onSpeechStatus(String status) async {
    debugPrint('SPEECH STATUS: $status');
    if (status == 'done') {
      await _finishListening();
    } else if (status == 'notListening') {
      // Some phones never send 'done': wait for the last words, then send.
      await Future.delayed(const Duration(seconds: 2));
      if (!_speech.isListening) await _finishListening();
    }
  }

  Future<void> _speak(String text) async {
    // When the tutor explains in Arabic, the voice of the language being
    // learned can't read it: speak only the parts in that language.
    final spoken = text
        .replaceAll(RegExp(r'[؀-ۿ][؀-ۿ\s،؟:«»"0-9]*'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (spoken.isEmpty) return;
    await _tts.setLanguage(ttsLocale(_lang));
    await _tts.speak(spoken);
  }

  /// Sends what the learner said to the tutor and speaks the answer.
  Future<void> _respond(String text) async {
    setState(() {
      _thinking = true;
      _tip = null;
    });
    TutorReply r;
    try {
      if (_tutor == null) throw StateError('AI tutor not available');
      r = await _tutor!.send(text);
    } catch (_) {
      r = TutorReply(reply: _fallbackReply[_lang] ?? _fallbackReply['es']!);
    }
    _messages.add(ChatMessage(type: MessageType.user, text: text));
    final tip = r.correction;
    if (tip != null && tip.isNotEmpty) {
      _messages.add(ChatMessage(type: MessageType.correction, text: tip));
    }
    _messages.add(ChatMessage(type: MessageType.tutor, text: r.reply));
    await ChatHistory.save(
      ChatRecord(
        id: _chatId,
        languageCode: _lang,
        scenario: widget.scenario,
        messages: List.of(_messages),
        updatedAt: DateTime.now(),
      ),
    );
    if (!mounted) return;
    setState(() {
      _reply = r.reply;
      _tip = r.correction;
      _turns++;
      _thinking = false;
    });
    await _speak(r.reply);
  }

  /// Sends what was heard, once.
  Future<void> _finishListening() async {
    if (!mounted || !_listening) return;
    setState(() => _listening = false);
    final heard = _transcript.trim();
    if (heard.isNotEmpty) await _respond(heard);
  }

  Future<void> _toggleListening() async {
    if (_listening) {
      await _speech.stop(); // _finishListening runs on 'done'
      return;
    }
    if (_thinking) return;
    if (!_available) {
      await _initializeSpeech();
    }
    if (!_available) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('chatSpeechUnavailable'.tr())),
        );
      }
      return;
    }
    await _tts.stop();
    _transcript = '';
    setState(() => _listening = true);
    await _speech.listen(
      listenOptions: stt.SpeechListenOptions(
        localeId: sttLocale(_lang),
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 3),
        listenMode: stt.ListenMode.dictation,
      ),
      onResult: (result) {
        debugPrint('SPEECH HEARD: ${result.recognizedWords}');
        if (!mounted) return;
        setState(() => _transcript = result.recognizedWords);
        if (result.finalResult) _finishListening();
      },
    );
    if (mounted) setState(() => _listening = true);
  }

  Future<void> _typeMessage() async {
    if (_thinking) return;
    final text = await showDialog<String>(
      context: context,
      builder: (_) => _TypeReplyDialog(languageCode: _lang),
    );
    if (!mounted) return;
    if (text == null || text.isEmpty) return;
    setState(() => _transcript = text);
    await _respond(text);
  }

  void _finish(BuildContext context) {
    _listening = false; // don't send anything after leaving
    _speech.stop();
    _tts.stop();

    // Closed without answering once: nothing to save or show.
    if (_turns == 0) {
      Navigator.of(context).pop();
      return;
    }

    // Opened from a chat: go back to it. The chat saves the practice
    // (call included) when it is closed, so it is not counted twice.
    if (widget.chatId != null) {
      Navigator.of(context).pop();
      return;
    }

    // Opened on its own: save it to the practice history (XP, streak,
    // weekly chart), then show the call as a chat.
    ProgressStore.record(PracticeSession(
      date: DateTime.now(),
      language: _lang,
      scenarioId: widget.scenario.id,
      scenarioTitle: widget.scenario.title,
      xp: widget.scenario.xp,
      seconds: DateTime.now().difference(_startedAt).inSeconds,
    ));

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ChatScreen(
          scenario: widget.scenario,
          record: ChatRecord(
            id: _chatId,
            languageCode: _lang,
            scenario: widget.scenario,
            messages: _messages,
            updatedAt: DateTime.now(),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _speech.stop();
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final status = _listening
        ? 'chatListening'.tr()
        : _thinking
        ? 'commonLoading'.tr()
        : 'chatTutorSpeaking'.tr(namedArgs: {'tutor': tutorNameFor(_lang)});

    return Scaffold(
      backgroundColor: AppColor.dark,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'scenarioVoicePractice'
                                  .tr(namedArgs: {'scenario': widget.scenario.title}),
                              style: AppTextStyles.bodyMuted
                                  .copyWith(color: AppColor.textOnDarkMuted),
                            ),
                          ),
                          CircleIconButton(
                            icon: Icons.close_rounded,
                            onTap: () => _finish(context),
                            size: 48,
                            background: AppColor.darkSurface,
                            color: Colors.white,
                            bordered: false,
                          ),
                        ],
                      ),
                      const Spacer(flex: 2),
                      const PulsingAvatar(size: 190),
                      const SizedBox(height: AppSpacing.xxxl),
                      Text(
                        status,
                        style: AppTextStyles.h2
                            .copyWith(color: Colors.white, fontSize: 24),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        _reply.isEmpty ? '' : '"$_reply"',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodyMuted.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        _transcript.isEmpty
                            ? 'chatTapMic'.tr(
                            namedArgs: {'language': languageNameKey(_lang).tr()})
                            : _transcript,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodyMuted
                            .copyWith(color: AppColor.textOnDarkMuted),
                      ),
                      if (_tip != null) ...[
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.auto_awesome_rounded,
                                color: AppColor.mint, size: 18),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                _tip!,
                                textAlign: TextAlign.center,
                                style: AppTextStyles.bodyMuted
                                    .copyWith(color: AppColor.mint),
                              ),
                            ),
                          ],
                        ),
                      ],
                      const Spacer(flex: 3),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircleIconButton(
                            icon: Icons.keyboard_alt_outlined,
                            onTap: _typeMessage,
                            size: 64,
                            background: AppColor.darkSurface,
                            color: Colors.white,
                            bordered: false,
                          ),
                          const SizedBox(width: 28),
                          GestureDetector(
                            onTap: _toggleListening,
                            child: Container(
                              width: 92,
                              height: 92,
                              decoration: BoxDecoration(
                                color:
                                _listening ? AppColor.mintDark : AppColor.primary,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                _listening
                                    ? Icons.stop_rounded
                                    : Icons.graphic_eq_rounded,
                                color: Colors.white,
                                size: 42,
                              ),
                            ),
                          ),
                          const SizedBox(width: 28),
                          CircleIconButton(
                            icon: Icons.volume_up_outlined,
                            onTap: () => _speak(_reply),
                            size: 64,
                            background: AppColor.darkSurface,
                            color: Colors.white,
                            bordered: false,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Keeps the TextEditingController alive until the dialog is really gone.
class _TypeReplyDialog extends StatefulWidget {
  const _TypeReplyDialog({required this.languageCode});

  final String languageCode;

  @override
  State<_TypeReplyDialog> createState() => _TypeReplyDialogState();
}

class _TypeReplyDialogState extends State<_TypeReplyDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final baseTheme = Theme.of(context);
    final hint = 'chatWriteIn'.tr(
      namedArgs: {'language': languageNameKey(widget.languageCode).tr()},
    );

    return Theme(
      data: baseTheme.copyWith(
        colorScheme: baseTheme.colorScheme.copyWith(
          primary: AppColor.primary,
          onPrimary: AppColor.white,
          surface: AppColor.background,
          onSurface: AppColor.primarytext,
        ),
        textSelectionTheme: TextSelectionThemeData(
          cursorColor: AppColor.primary,
          selectionColor: AppColor.primary.withValues(alpha: 0.25),
          selectionHandleColor: AppColor.primary,
        ),
      ),
      child: AlertDialog(
        backgroundColor: AppColor.background,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25),
          side: const BorderSide(color: AppColor.secondary2, width: 1),
        ),
        title: Text(
          'chatTypeReply'.tr(),
          style: GoogleFonts.bricolageGrotesque(
            color: AppColor.primarytext,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: TextField(
          controller: _controller,
          autofocus: true,
          cursorColor: AppColor.primary,
          textInputAction: TextInputAction.send,
          onSubmitted: (v) => Navigator.pop(context, v.trim()),
          style: const TextStyle(color: AppColor.primarytext),
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColor.white,
            hintText: hint,
            hintStyle: const TextStyle(color: AppColor.gray1),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: const BorderSide(color: AppColor.secondary2, width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: const BorderSide(color: AppColor.primary, width: 1.5),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: const BorderSide(color: AppColor.secondary2, width: 1),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'commonCancel'.tr(),
              style: const TextStyle(
                color: AppColor.gray1,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColor.primary,
              foregroundColor: AppColor.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            onPressed: () => Navigator.pop(context, _controller.text.trim()),
            child: Text('commonSend'.tr()),
          ),
        ],
      ),
    );
  }
}
