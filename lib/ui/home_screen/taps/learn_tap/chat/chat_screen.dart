import 'package:depi_final_project/core/widgets/tag_chip.dart';
import 'package:depi_final_project/core/widgets/tutor_avatar.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:depi_final_project/data/models/chat_message.dart';
import 'package:depi_final_project/data/models/scenario.dart';
import 'package:depi_final_project/data/saved_words.dart';
import 'package:depi_final_project/ui/home_screen/taps/learn_tap/results/results_screen.dart';
import 'package:depi_final_project/ui/home_screen/taps/learn_tap/voice_call/voice_call_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:depi_final_project/core/app_color/app_color.dart';
import 'package:depi_final_project/core/app_spacing/app_spacing.dart';
import 'package:depi_final_project/core/theme/app_text_styles.dart';
import '../../../../../data/models/chat_history.dart';
import '../../../../../data/firebase_ai/ai_tutor_service.dart';
import '../../../../../data/learning/language_repository.dart';
import '../../../../../data/learning/learning_language.dart';
import '../../../../../data/learning/learning_language_cubit.dart';
import 'widgets/chat_input_bar.dart';
import 'widgets/message_bubble.dart';
import 'widgets/word_popup.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.scenario, this.record});

  final Scenario scenario;

  /// A saved chat to continue, or null to start a new one.
  final ChatRecord? record;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  WordDefinition? _selected;
  final _scrollController = ScrollController();
  List<ChatMessage> _messages = [];
  Map<String, WordDefinition> _dictionary = {};
  late final String _lang;
  bool _loading = true;
  AiTutorService? _tutor;
  bool _busy = false;
  late final String _chatId;

  @override
  void initState() {
    super.initState();
    _lang = context.read<LearningLanguageCubit>().state;
    _chatId = widget.record?.id ??
        DateTime.now().microsecondsSinceEpoch.toString();
    ChatHistory.changes.addListener(_refresh);
    _load();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    ChatHistory.changes.removeListener(_refresh);
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final repo = DataRepository(_lang);
    final dict = await repo.dictionary();
    if (!mounted) return;
    final saved = List<ChatMessage>.of(widget.record?.messages ?? const []);
    _createTutor(saved);
    setState(() {
      _messages = saved;
      _dictionary = dict;
      _loading = false;
    });
    _scrollDown();
  }

  void _createTutor(List<ChatMessage> history) {
    try {
      _tutor = AiTutorService(
        languageName: languageNameKey(_lang).replaceFirst('language', ''),
        uiLanguageName: context.locale.languageCode == 'ar' ? 'Arabic' : 'English',
        tutorName: tutorNameFor(_lang),
        scenario: widget.scenario,
        openingMessages: history,
      );
    } catch (e) {
      debugPrint('AI INIT ERROR: $e');
      _tutor = null; // scripted replies are used instead
    }
  }

  Future<void> _openVoiceCall() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => VoiceCallScreen(
          scenario: widget.scenario,
          chatId: _chatId,
          messages: _messages,
        ),
      ),
    );
    if (!mounted) return;
    // Show what was said in the call, and let the tutor remember it.
    setState(() => _createTutor(_messages));
    _scrollDown();
  }

  void _finishChat() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ResultsScreen(
          scenario: widget.scenario,
          messages: List.of(_messages),
        ),
      ),
    );
  }

  void _scrollDown() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage(String text) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _messages.add(ChatMessage(type: MessageType.user, text: text));
      _messages.add(const ChatMessage(type: MessageType.tutor, text: '…'));
    });
    _scrollDown();
    final index = _messages.length - 1;

    TutorReply reply;
    try {
      if (_tutor == null) throw StateError('AI tutor not available');
      reply = await _tutor!.send(text);
    } catch (_) {
      // No internet, quota reached or AI not enabled: keep the app usable.
      reply = TutorReply(reply: _replyTo(text));
    }
    // Update the list first, so the chat is saved even if the screen was closed.
    _messages[index] = ChatMessage(type: MessageType.tutor, text: reply.reply);
    final tip = reply.correction;
    if (tip != null && tip.isNotEmpty) {
      _messages.insert(index, ChatMessage(type: MessageType.correction, text: tip));
    }
    _busy = false;
    if (mounted) {
      setState(() {});
      _scrollDown();
    }
    await ChatHistory.save(
      ChatRecord(
        id: _chatId,
        languageCode: _lang,
        scenario: widget.scenario,
        messages: List.of(_messages),
        updatedAt: DateTime.now(),
      ),
    );
  }

  String _replyTo(String text) {
    final t = text.toLowerCase();
    const hello = {
      'es': '¡Hola! Me alegra practicar contigo. ¿Qué te gustaría hacer hoy?',
      'en': "Hello! I'm glad to practice with you. What would you like to do today?",
      'fr': "Bonjour ! Je suis ravie de pratiquer avec toi. Que voudrais-tu faire aujourd'hui ?",
    };
    const thanks = {
      'es': '¡De nada! También puedes decir “muchas gracias”.',
      'en': "You're welcome! You can also say “thank you so much”.",
      'fr': 'De rien ! Tu peux aussi dire « merci beaucoup ».',
    };
    const generic = {
      'es': '¡Muy bien! ¿Puedes contarme un poco más?',
      'en': 'Very good! Can you tell me a little more?',
      'fr': "Très bien ! Peux-tu m'en dire un peu plus ?",
    };
    if (['hola', 'hello', 'hi', 'bonjour'].any(t.contains)) return hello[_lang]!;
    if (['gracias', 'thank', 'merci'].any(t.contains)) return thanks[_lang]!;
    return generic[_lang]!;
  }

  void _onWordTap(String raw) {
    // Keep apostrophes so words like I'd / j'ai / aujourd'hui are found.
    final key = raw
        .toLowerCase()
        .replaceAll(RegExp(r"[^\p{L}']", unicode: true), '')
        .replaceAll(RegExp(r"^'+|'+$"), '');
    if (key.isEmpty) return;
    setState(() {
      _selected = _dictionary[key] ??
          WordDefinition(
            word: key,
            pronunciation: '',
            translation: 'chatNoTranslation'.tr(),
            partOfSpeech: 'word',
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    return Scaffold(
      backgroundColor: AppColor.background,
      body: SafeArea(
        child: Column(
          children: [
            _Header(
              scenario: widget.scenario,
              tutorName: tutorNameFor(_lang),
              // Shown once the learner has said something.
              onFinish: !_busy && _messages.any((m) => m.type == MessageType.user)
                  ? _finishChat
                  : null,
            ),
            const Divider(),
            Expanded(
              child: Stack(
                children: [
                  GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onTap: () => setState(() => _selected = null),
                    child: ListView(
                      controller: _scrollController,
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.md,
                        AppSpacing.lg,
                        AppSpacing.xxl,
                      ),
                      children: [
                        Center(
                          child: TagChip(
                            label: 'chatTapToTranslate'.tr(),
                            background: AppColor.surfaceMuted,
                            foreground: AppColor.textSecondary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        for (final m in _messages) ...[
                          MessageBubble(message: m, onWordTap: _onWordTap),
                          const SizedBox(height: AppSpacing.md),
                        ],
                      ],
                    ),
                  ),
                  if (_selected != null)
                    Positioned(
                      left: AppSpacing.sm,
                      right: AppSpacing.sm,
                      bottom: AppSpacing.sm,
                      child: WordPopup(
                        definition: _selected!,
                        onClose: () => setState(() => _selected = null),
                        onSave: () {
                          SavedWords.save(_selected!);
                          setState(() => _selected = null);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content: Text('chatSavedToVault'.tr())),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
            ChatInputBar(
              hint: 'chatReplyIn'.tr(namedArgs: {'language': languageNameKey(_lang).tr()}),
              onMic: _openVoiceCall,
              onSend: _sendMessage,
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.scenario,
    required this.tutorName,
    this.onFinish,
  });

  final VoidCallback? onFinish;

  final Scenario scenario;
  final String tutorName;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.sm, AppSpacing.sm, AppSpacing.lg, AppSpacing.md),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.chevron_left_rounded, size: 32),
          ),
          const TutorAvatar(size: 48),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tutorName, style: AppTextStyles.title),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppColor.mintDark,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        '${scenario.title} · ${scenario.level.label}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (onFinish != null)
            TextButton(
              onPressed: onFinish,
              child: Text(
                context.locale.languageCode == 'ar' ? 'إنهاء' : 'Finish',
              ),
            ),
        ],
      ),
    );
  }
}