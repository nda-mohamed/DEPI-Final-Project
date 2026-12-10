import 'package:depi_final_project/core/app_color/app_color.dart';
import 'package:depi_final_project/core/app_spacing/app_spacing.dart';
import 'package:depi_final_project/core/theme/app_text_styles.dart';
import 'package:depi_final_project/core/widgets/buttons/circle_icon_button.dart';
import 'package:depi_final_project/data/learning/learning_language.dart';
import 'package:depi_final_project/data/learning/learning_language_cubit.dart';
import 'package:depi_final_project/data/models/scenario.dart';
import 'package:depi_final_project/ui/home_screen/taps/learn_tap/results/results_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../../../../../data/firebase_ai/ai_tutor_service.dart';
import 'widgets/pulsing_avatar.dart';

class VoiceCallScreen extends StatefulWidget {
  const VoiceCallScreen({super.key, required this.scenario});

  final Scenario scenario;

  @override
  State<VoiceCallScreen> createState() => _VoiceCallScreenState();
}

class _VoiceCallScreenState extends State<VoiceCallScreen> {
  final _speech = stt.SpeechToText();
  final _tts = FlutterTts();
  late final String _lang;
  AiTutorService? _tutor;

  bool _available = false;
  bool _listening = false;
  bool _thinking = true;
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
    _initializeSpeech();
    // context.locale can't be read in initState, so start after the first frame.
    WidgetsBinding.instance.addPostFrameCallback((_) => _boot());
  }

  Future<void> _boot() async {
    if (!mounted) return;
    try {
      _tutor = AiTutorService(
        languageName: languageNameKey(_lang).replaceFirst('language', ''),
        uiLanguageName:
        context.locale.languageCode == 'ar' ? 'Arabic' : 'English',
        tutorName: tutorNameFor(_lang),
        scenario: widget.scenario,
        openingMessages: const [],
      );
    } catch (_) {
      _tutor = null;
    }
    TutorReply r;
    try {
      if (_tutor == null) throw StateError('AI tutor not available');
      r = await _tutor!.start();
    } catch (_) {
      r = TutorReply(reply: _fallbackOpen[_lang] ?? _fallbackOpen['es']!);
    }
    if (!mounted) return;
    setState(() {
      _reply = r.reply;
      _tip = null;
      _thinking = false;
    });
    await _speak(r.reply);
  }

  Future<void> _initializeSpeech() async {
    _available = await _speech.initialize(
      onStatus: (status) {
        if (status == 'notListening' && mounted) {
          setState(() => _listening = false);
        }
      },
      onError: (_) {
        if (mounted) setState(() => _listening = false);
      },
    );
    if (mounted) setState(() {});
  }

  Future<void> _speak(String text) async {
    await _tts.setLanguage(ttsLocale(_lang));
    await _tts.speak(text);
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
    if (!mounted) return;
    setState(() {
      _reply = r.reply;
      _tip = r.correction;
      _thinking = false;
    });
    await _speak(r.reply);
  }

  Future<void> _toggleListening() async {
    if (_listening) {
      await _speech.stop();
      setState(() => _listening = false);
      final heard = _transcript.trim();
      if (heard.isNotEmpty) await _respond(heard);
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
    await _speech.listen(
      listenOptions: stt.SpeechListenOptions(
        localeId: sttLocale(_lang),
        listenFor: const Duration(seconds: 30),
        listenMode: stt.ListenMode.dictation,
      ),
      onResult: (result) {
        if (mounted) setState(() => _transcript = result.recognizedWords);
      },
    );
    if (mounted) setState(() => _listening = true);
  }

  Future<void> _typeMessage() async {
    if (_thinking) return;
    final controller = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('chatTypeReply'.tr()),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'chatWriteIn'
                .tr(namedArgs: {'language': languageNameKey(_lang).tr()}),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('commonCancel'.tr()),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: Text('commonSend'.tr()),
          ),
        ],
      ),
    );
    controller.dispose();
    if (text == null || text.isEmpty) return;
    setState(() => _transcript = text);
    await _respond(text);
  }

  void _finish(BuildContext context) {
    _speech.stop();
    _tts.stop();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ResultsScreen(scenario: widget.scenario),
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
    );
  }
}