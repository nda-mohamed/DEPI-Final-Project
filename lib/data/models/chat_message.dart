enum MessageType { tutor, user, correction }

class ChatMessage {
  const ChatMessage({
    required this.type,
    required this.text,
    this.highlight,
  });

  final MessageType type;
  final String text;

  /// A word inside [text] to highlight (e.g. the key phrase).
  final String? highlight;
}

class WordDefinition {
  const WordDefinition({
    required this.word,
    required this.pronunciation,
    required this.translation,
    required this.partOfSpeech,
    this.translationAr = '',
    this.language = '',
  });

  final String word;
  final String pronunciation;

  /// Main translation: English for Spanish/French words,
  /// Arabic for English words.
  final String translation;

  /// Arabic translation shown under the English one (Spanish/French words).
  /// Empty when [translation] is already Arabic.
  final String translationAr;
  final String partOfSpeech;

  /// Language of [word] (es / en / fr). Empty for words saved before the
  /// Vault was split by language: those show in every language.
  final String language;

  WordDefinition withLanguage(String code) => WordDefinition(
        word: word,
        pronunciation: pronunciation,
        translation: translation,
        translationAr: translationAr,
        partOfSpeech: partOfSpeech,
        language: code,
      );

  Map<String, dynamic> toJson() => {
        'word': word,
        'pronunciation': pronunciation,
        'translation': translation,
        'translationAr': translationAr,
        'partOfSpeech': partOfSpeech,
        'language': language,
      };

  factory WordDefinition.fromJson(Map<String, dynamic> j) => WordDefinition(
        word: j['word'] as String,
        pronunciation: j['pronunciation'] as String? ?? '',
        translation: j['translation'] as String? ?? '',
        translationAr: j['translationAr'] as String? ?? '',
        partOfSpeech: j['partOfSpeech'] as String? ?? '',
        language: j['language'] as String? ?? '',
      );
}
