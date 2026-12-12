class Language {
  final String code;
  final String name;

  const Language({required this.code, required this.name});

  /// Languages that have lessons (assets/data/es, en, fr). The others are
  /// shown as "Coming soon" and can't be picked yet.
  static const _available = {'ES', 'EN', 'FR'};

  bool get isAvailable => _available.contains(code);
}

const allLanguages = <Language>[
  Language(code: 'ES', name: 'Spanish'),
  Language(code: 'EN', name: 'English'),
  Language(code: 'FR', name: 'French'),
  Language(code: 'JP', name: 'Japanese'),
  Language(code: 'DE', name: 'German'),
  Language(code: 'IT', name: 'Italian'),
  Language(code: 'PT', name: 'Portuguese'),
  Language(code: 'KR', name: 'Korean'),
  Language(code: 'ZH', name: 'Chinese'),
  Language(code: 'AR', name: 'Arabic'),
  Language(code: 'RU', name: 'Russian'),
  Language(code: 'TR', name: 'Turkish'),
  Language(code: 'NL', name: 'Dutch'),
  Language(code: 'SV', name: 'Swedish'),
  Language(code: 'EL', name: 'Greek'),
];
