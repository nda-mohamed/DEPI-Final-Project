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
}
