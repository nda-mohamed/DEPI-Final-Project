import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models/chat_message.dart';

/// Words saved to the Vault, kept on the phone (SharedPreferences).
/// Shared by the chat and the Vault tab.
abstract final class SavedWords {
  static final ValueNotifier<List<WordDefinition>> words =
      ValueNotifier<List<WordDefinition>>(const []);
  static const _storageKey = 'hablo.saved_words';

  static Future<void> load() async {
    final preferences = await SharedPreferences.getInstance();
    final stored = preferences.getString(_storageKey);
    if (stored == null) return;
    try {
      final decoded =
          (jsonDecode(stored) as List<dynamic>).cast<Map<String, dynamic>>();
      // Words saved before the language / Arabic fields existed get ''.
      words.value = List.unmodifiable(decoded.map(WordDefinition.fromJson));
    } on FormatException {
      await preferences.remove(_storageKey);
    } on TypeError {
      await preferences.remove(_storageKey);
    }
  }

  static Future<void> _persist() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _storageKey,
      jsonEncode(words.value.map((w) => w.toJson()).toList()),
    );
  }

  /// Same word in the same language (a word saved before the Vault was split
  /// by language matches any language).
  static bool _same(WordDefinition a, WordDefinition b) =>
      a.word.toLowerCase() == b.word.toLowerCase() &&
      (a.language == b.language || a.language.isEmpty || b.language.isEmpty);

  static bool contains(WordDefinition definition) =>
      words.value.any((saved) => _same(saved, definition));

  static void save(WordDefinition definition) {
    if (contains(definition)) return;
    words.value = List.unmodifiable([...words.value, definition]);
    _persist();
  }

  /// Puts a removed word back where it was (used by Undo).
  static void restore(WordDefinition definition, int index) {
    if (contains(definition)) return;
    final list = [...words.value];
    list.insert(index.clamp(0, list.length), definition);
    words.value = List.unmodifiable(list);
    _persist();
  }

  static void remove(WordDefinition definition) {
    words.value = List.unmodifiable(
        words.value.where((saved) => !_same(saved, definition)));
    _persist();
  }
}
