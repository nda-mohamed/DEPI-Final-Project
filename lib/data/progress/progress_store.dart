import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// One finished practice: a voice call, or a text chat where the learner
/// sent at least one message.
class PracticeSession {
  const PracticeSession({
    required this.date,
    required this.language,
    required this.scenarioTitle,
    required this.xp,
    required this.seconds,
    this.scenarioId,
  });

  final DateTime date;

  /// Language being learned (es / en / fr).
  final String language;

  /// Stable id from scenarios.json (cafe, hotel, ...); null for free chats.
  final String? scenarioId;
  final String scenarioTitle;
  final int xp;

  /// How long the practice lasted.
  final int seconds;

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'language': language,
        'scenarioId': scenarioId,
        'scenarioTitle': scenarioTitle,
        'xp': xp,
        'seconds': seconds,
      };

  factory PracticeSession.fromJson(Map<String, dynamic> j) => PracticeSession(
        date: DateTime.parse(j['date'] as String),
        language: j['language'] as String,
        scenarioId: j['scenarioId'] as String?,
        scenarioTitle: j['scenarioTitle'] as String,
        xp: j['xp'] as int,
        seconds: j['seconds'] as int,
      );
}

/// Every practice session, saved on the device (SharedPreferences).
/// XP, streak, the weekly chart and achievements are all computed from it.
abstract final class ProgressStore {
  static final ValueNotifier<List<PracticeSession>> sessions =
      ValueNotifier<List<PracticeSession>>(const []);
  static const _storageKey = 'progress.sessions';

  /// Number of scenarios in scenarios.json (the same 6 in every language).
  static const scenarioCount = 6;

  static Future<void> load() async {
    final preferences = await SharedPreferences.getInstance();
    final stored = preferences.getString(_storageKey);
    if (stored == null) return;
    try {
      final decoded = (jsonDecode(stored) as List<dynamic>)
          .cast<Map<String, dynamic>>()
          .map(PracticeSession.fromJson);
      sessions.value = List.unmodifiable(decoded);
    } on FormatException {
      await preferences.remove(_storageKey);
    } on TypeError {
      await preferences.remove(_storageKey);
    }
  }

  static Future<void> record(PracticeSession session) async {
    sessions.value = List.unmodifiable([...sessions.value, session]);
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _storageKey,
      jsonEncode(sessions.value.map((s) => s.toJson()).toList()),
    );
  }

  // ---------------------------------------------------------------- stats

  static int totalXp(List<PracticeSession> list) =>
      list.fold(0, (sum, s) => sum + s.xp);

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  static Set<DateTime> _practiceDays(List<PracticeSession> list) =>
      list.map((s) => _day(s.date)).toSet();

  /// Days in a row with practice, ending today (or yesterday, so the streak
  /// isn't lost before the learner has had a chance to practise today).
  static int currentStreak(List<PracticeSession> list, {DateTime? now}) {
    final days = _practiceDays(list);
    var day = _day(now ?? DateTime.now());
    if (!days.contains(day)) day = day.subtract(const Duration(days: 1));
    var streak = 0;
    while (days.contains(day)) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }

  /// Longest run of consecutive practice days ever.
  static int longestStreak(List<PracticeSession> list) {
    final days = _practiceDays(list).toList()..sort();
    var best = 0, run = 0;
    DateTime? previous;
    for (final day in days) {
      final consecutive = previous != null &&
          day.difference(previous).inDays == 1;
      run = consecutive ? run + 1 : 1;
      if (run > best) best = run;
      previous = day;
    }
    return best;
  }

  /// Minutes practised on each day of the current week, Monday first.
  static List<int> minutesThisWeek(List<PracticeSession> list,
      {DateTime? now}) {
    final today = _day(now ?? DateTime.now());
    final monday = today.subtract(Duration(days: today.weekday - 1));
    final seconds = List<int>.filled(7, 0);
    for (final s in list) {
      final index = _day(s.date).difference(monday).inDays;
      if (index >= 0 && index < 7) seconds[index] += s.seconds;
    }
    return seconds.map((sec) => (sec / 60).round()).toList();
  }

  /// Different scenarios completed (any language).
  static int scenariosCompleted(List<PracticeSession> list) => list
      .map((s) => s.scenarioId)
      .whereType<String>()
      .toSet()
      .length;
}
