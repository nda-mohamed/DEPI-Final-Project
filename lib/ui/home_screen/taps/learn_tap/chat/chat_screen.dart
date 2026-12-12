import 'package:depi_final_project/core/widgets/tag_chip.dart';
import 'package:depi_final_project/core/widgets/tutor_avatar.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:depi_final_project/data/models/chat_message.dart';
import 'package:depi_final_project/data/models/scenario.dart';
import 'package:depi_final_project/data/progress/progress_store.dart';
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
import '../../../../../data/firebase_ai/word_translator.dart';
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
  bool _translating = false; // the AI is translating the selected word
  // For the practice history: the chat counts once the learner says
  // something new (written here or spoken in a call opened from here).
  final DateTime _startedAt = DateTime.now();
  int _userMessagesAtStart = 0;
  int _wordRequest = 0; // ignores late answers for a word no longer shown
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
    _recordPractice();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final repo = DataRepository(_lang);
    final chat = await repo.openingChat(widget.scenario.id);
    final dict = await repo.dictionary();
    if (!mounted) return;
    // A saved chat continues where it stopped; a new one starts with the
    // scenario's scripted opening (café) or a greeting from the tutor.
    final saved = List<ChatMessage>.of(widget.record?.messages ?? chat);
    _userMessagesAtStart = _userMessageCount(saved);
    _createTutor(saved);
    setState(() {
      _messages = saved;
      _dictionary = dict;
      _loading = false;
    });
    _scrollDown();
    if (_messages.isEmpty) await _tutorOpens();
  }

  int _userMessageCount(List<ChatMessage> list) =>
      list.where((m) => m.type == MessageType.user).length;

  /// The tutor says the first line of a new chat.
  Future<void> _tutorOpens() async {
    setState(() {
      _busy = true;
      _messages.add(const ChatMessage(type: MessageType.tutor, text: '…'));
    });
    String text;
    try {
      if (_tutor == null) throw StateError('AI tutor not available');
      text = (await _tutor!.start()).reply;
    } catch (_) {
      text = _fallbackGreeting[_lang] ?? _fallbackGreeting['es']!;
    }
    _messages[_messages.length - 1] =
        ChatMessage(type: MessageType.tutor, text: text);
    _busy = false;
    if (mounted) {
      setState(() {});
      _scrollDown();
    }
  }

  static const _fallbackGreeting = {
    'es': '¡Hola! ¿Qué te gustaría hacer hoy?',
    'en': 'Hello! What would you like to do today?',
    'fr': "Bonjour ! Que voudrais-tu faire aujourd'hui ?",
  };

  /// Saves this chat to the practice history (XP, streak, weekly chart)
  /// if the learner said something new in it.
  void _recordPractice() {
    if (_userMessageCount(_messages) <= _userMessagesAtStart) return;
    ProgressStore.record(PracticeSession(
      date: DateTime.now(),
      language: _lang,
      scenarioId: widget.scenario.id,
      scenarioTitle: widget.scenario.title,
      xp: widget.scenario.xp,
      seconds: DateTime.now().difference(_startedAt).inSeconds,
    ));
  }

  void _createTutor(List<ChatMessage> history) {
    try {
      _tutor = AiTutorService(
        languageName: languageNameKey(_lang).replaceFirst('language', ''),
        // Tips in Fusha, not a dialect, when the app is in Arabic.
        uiLanguageName: context.locale.languageCode == 'ar'
            ? 'Modern Standard Arabic (الفصحى, no dialect)'
            : 'English',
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

  /// Arabic letters: a dictionary entry written in Arabic can be shown as is.
  static final _arabic = RegExp(r'[؀-ۿ]');

  Future<void> _onWordTap(String raw, String sentence) async {
    // Keep apostrophes so words like I'd / j'ai / aujourd'hui are found.
    final key = raw
        .toLowerCase()
        .replaceAll(RegExp(r"[^\p{L}']", unicode: true), '')
        .replaceAll(RegExp(r"^'+|'+$"), '');
    // Arabic words (the tutor's explanations) need no translation.
    if (key.isEmpty || _arabic.hasMatch(key)) return;

    final local = _dictionary[key];
    // The local dictionary already has the Arabic meaning (English words are
    // translated straight to Arabic; Spanish/French have translationAr):
    // no AI needed.
    if (local != null &&
        (local.translationAr.isNotEmpty || _arabic.hasMatch(local.translation))) {
      setState(() {
        _selected = local;
        _translating = false;
      });
      return;
    }

    // Otherwise ask the AI (English + Arabic for Spanish/French words).
    final request = ++_wordRequest;
    setState(() {
      _selected = WordDefinition(
        word: key,
        pronunciation: local?.pronunciation ?? '',
        translation: '',
        partOfSpeech: '',
      );
      _translating = true;
    });

    WordDefinition result;
    try {
      result = await WordTranslator.instance.translate(
        word: key,
        sentence: sentence,
        languageCode: _lang,
        languageName: languageNameKey(_lang).replaceFirst('language', ''),
      );
      if (result.pronunciation.isEmpty && local != null) {
        result = WordDefinition(
          word: result.word,
          pronunciation: local.pronunciation,
          translation: result.translation,
          translationAr: result.translationAr,
          partOfSpeech: result.partOfSpeech,
        );
      }
    } catch (_) {
      // Offline or AI unavailable: show what the local dictionary has.
      result = local ??
          WordDefinition(
            word: key,
            pronunciation: '',
            translation: 'chatNoTranslation'.tr(),
            partOfSpeech: '',
          );
    }

    // Ignore the answer if the user closed the card or tapped another word.
    if (!mounted || request != _wordRequest || _selected == null) return;
    setState(() {
      _selected = result;
      _translating = false;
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
                          MessageBubble(
                            message: m,
                            onWordTap: (w) => _onWordTap(w, m.text),
                          ),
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
                        loading: _translating,
                        onClose: () => setState(() => _selected = null),
                        onSave: () {
                          // Remember the language, so the Vault can show
                          // each language's words on their own.
                          SavedWords.save(_selected!.withLanguage(_lang));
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