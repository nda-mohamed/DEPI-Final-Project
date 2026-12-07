const _names = {'es': 'Spanish', 'en': 'English', 'fr': 'French'};
const _tutors = {'es': 'Sofía', 'en': 'Emma', 'fr': 'Camille'};
const _tts = {'es': 'es-ES', 'en': 'en-US', 'fr': 'fr-FR'};
const _stt = {'es': 'es_ES', 'en': 'en_US', 'fr': 'fr_FR'};

/// Localization key for a language name, e.g. languageEnglish.
String languageNameKey(String code) => 'language${_names[code] ?? 'Spanish'}';

/// Name of the AI tutor for the language being learned.
String tutorNameFor(String code) => _tutors[code] ?? 'Sofía';

/// Locale for flutter_tts.
String ttsLocale(String code) => _tts[code] ?? 'es-ES';

/// Locale for speech_to_text.
String sttLocale(String code) => _stt[code] ?? 'es_ES';