import 'package:easy_localization/easy_localization.dart';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:depi_final_project/data/models/chat_message.dart';

enum Rating { again, hard, easy }

class WordProgress {
  final int strength; // 0..5
  final int seen;
  final DateTime nextReview;

  const WordProgress({
    required this.strength,
    required this.seen,
    required this.nextReview,
  });

  /// New word: strength 0, due right away.
  factory WordProgress.fresh() =>
      WordProgress(strength: 0, seen: 0, nextReview: DateTime.now());

  // For testing: change days to minutes, then change them back.
  static const _hardDelay = Duration(days: 1);
  static const _easyDelay = Duration(days: 4);

  bool get isMastered => strength >= 5;

  bool get isDueToday {
    final now = DateTime.now();
    final endOfToday = DateTime(now.year, now.month, now.day + 1);
    return nextReview.isBefore(endOfToday);
  }

  String get nextReviewLabel {
    final now = DateTime.now();
    final today = DateTime.utc(now.year, now.month, now.day);
    final day =
        DateTime.utc(nextReview.year, nextReview.month, nextReview.day);
    final diff = day.difference(today).inDays;
    if (diff <= 0) return 'vaultToday'.tr();
    if (diff == 1) return 'vaultTomorrow'.tr();
    return 'vaultInDays'.tr(namedArgs: {'n': '$diff'});
  }

  WordProgress after(Rating rating) {
    final now = DateTime.now();
    return switch (rating) {
      Rating.again => WordProgress(
          strength: (strength - 1).clamp(0, 5),
          seen: seen + 1,
          nextReview: now.add(const Duration(minutes: 1)),
        ),
      Rating.hard => WordProgress(
          strength: strength,
          seen: seen + 1,
          nextReview: now.add(_hardDelay),
        ),
      Rating.easy => WordProgress(
          strength: (strength + 1).clamp(0, 5),
          seen: seen + 1,
          nextReview: now.add(_easyDelay),
        ),
    };
  }

  Map<String, dynamic> toJson() => {
        'strength': strength,
        'seen': seen,
        'nextReview': nextReview.toIso8601String(),
      };

  factory WordProgress.fromJson(Map<String, dynamic> json) => WordProgress(
        strength: json['strength'] as int,
        seen: json['seen'] as int,
        nextReview: DateTime.parse(json['nextReview'] as String),
      );
}

/// Review progress of every saved word, kept on the phone.
/// Key: "language|word" (just "word" for words saved before the Vault was
/// split by language), so the same word in two languages is two entries.
abstract final class WordProgressStore {
  static final ValueNotifier<Map<String, WordProgress>> progress =
      ValueNotifier<Map<String, WordProgress>>({});
  static const _key = 'vault.progress';

  static String keyOf(WordDefinition w) {
    final word = w.word.toLowerCase();
    return w.language.isEmpty ? word : '${w.language}|$word';
  }

  static WordProgress of(WordDefinition w) =>
      progress.value[keyOf(w)] ?? WordProgress.fresh();

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(_key);
    if (stored == null) return;
    try {
      final map = jsonDecode(stored) as Map<String, dynamic>;
      progress.value = map.map((k, v) =>
          MapEntry(k, WordProgress.fromJson(v as Map<String, dynamic>)));
    } catch (_) {
      await prefs.remove(_key);
    }
  }

  static Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(progress.value.map((k, v) => MapEntry(k, v.toJson()))),
    );
  }

  static void rate(WordDefinition w, Rating rating) {
    final updated = of(w).after(rating);
    progress.value = {...progress.value, keyOf(w): updated};
    _persist();
  }

  /// Puts back a word's progress after Undo. Nothing to do if it had none.
  static void restore(WordDefinition w, WordProgress? p) {
    if (p == null) return;
    progress.value = {...progress.value, keyOf(w): p};
    _persist();
  }

  static void remove(WordDefinition w) {
    progress.value = {...progress.value}..remove(keyOf(w));
    _persist();
  }
}
