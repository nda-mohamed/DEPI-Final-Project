import 'dart:convert';

import 'package:firebase_ai/firebase_ai.dart';

import 'package:depi_final_project/data/firebase_ai/ai_tutor_service.dart';
import 'package:depi_final_project/data/models/chat_message.dart';

/// Translates any tapped word with Gemini (Firebase AI Logic), using the
/// sentence it came from so the meaning fits the context.
///
/// Spanish / French words get an English AND an Arabic translation.
/// English words get an Arabic translation only.
class WordTranslator {
  WordTranslator._();

  static final WordTranslator instance = WordTranslator._();

  GenerativeModel? _model;

  /// Words already translated in this session: "fr|bonjour" -> definition.
  final Map<String, WordDefinition> _cache = {};

  GenerativeModel get _gemini => _model ??= FirebaseAI.googleAI().generativeModel(
        model: AiTutorService.modelName,
        generationConfig: GenerationConfig(
          temperature: 0.2,
          maxOutputTokens: 200,
          responseMimeType: 'application/json',
        ),
      );

  /// [languageCode] is the language being learned (en / es / fr),
  /// [languageName] its English name (English / Spanish / French).
  /// Throws when the AI can't be reached; the caller shows a fallback.
  Future<WordDefinition> translate({
    required String word,
    required String sentence,
    required String languageCode,
    required String languageName,
  }) async {
    final key = '$languageCode|${word.toLowerCase()}';
    final cached = _cache[key];
    if (cached != null) return cached;

    final prompt = '''
Translate the $languageName word "$word" into English and into Arabic.
It appears in this sentence: "$sentence"
Give the meaning that fits this sentence.
The Arabic must be Modern Standard Arabic (الفصحى), never a dialect or slang
(for example حُمّى not سخونية, وصفة طبية not روشتة, متجر not محل).

Return ONLY valid JSON, exactly:
{"english": "<short English translation, 1 to 4 words>",
 "arabic": "<short Modern Standard Arabic translation, 1 to 4 words>",
 "pronunciation": "<simple pronunciation in Latin letters, like /bohn-ZHOOR/>",
 "partOfSpeech": "<part of speech in English, like noun or verb>"}
''';

    final response = await _gemini
        .generateContent([Content.text(prompt)])
        .timeout(const Duration(seconds: 15));
    final raw = response.text?.trim() ?? '';
    final cleaned = raw.replaceAll(RegExp(r'^```(?:json)?|```$'), '').trim();
    final j = jsonDecode(cleaned) as Map<String, dynamic>;

    final english = (j['english'] as String?)?.trim() ?? '';
    final arabic = (j['arabic'] as String?)?.trim() ?? '';
    if (english.isEmpty && arabic.isEmpty) throw StateError('Empty translation');

    // An English word only needs its Arabic meaning (like the English
    // dictionary); other languages show English with Arabic under it.
    final isEnglish = languageCode == 'en';
    final definition = WordDefinition(
      word: word,
      pronunciation: (j['pronunciation'] as String?)?.trim() ?? '',
      translation: isEnglish || english.isEmpty ? arabic : english,
      translationAr: isEnglish || english.isEmpty ? '' : arabic,
      partOfSpeech: (j['partOfSpeech'] as String?)?.trim() ?? '',
    );
    _cache[key] = definition;
    return definition;
  }
}
