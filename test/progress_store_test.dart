import 'package:depi_final_project/data/progress/progress_store.dart';
import 'package:flutter_test/flutter_test.dart';

PracticeSession _at(DateTime date, {String? id, int xp = 40, int seconds = 300}) =>
    PracticeSession(
      date: date,
      language: 'es',
      scenarioId: id,
      scenarioTitle: 'Test',
      xp: xp,
      seconds: seconds,
    );

void main() {
  // A Wednesday.
  final now = DateTime(2026, 12, 16, 18);

  test('total XP adds every session', () {
    final list = [_at(now, xp: 40), _at(now, xp: 50)];
    expect(ProgressStore.totalXp(list), 90);
  });

  test('streak counts consecutive days ending today', () {
    final list = [
      _at(now),
      _at(now.subtract(const Duration(days: 1))),
      _at(now.subtract(const Duration(days: 2))),
      _at(now.subtract(const Duration(days: 4))), // gap before this one
    ];
    expect(ProgressStore.currentStreak(list, now: now), 3);
  });

  test('streak is kept until the end of today if yesterday was practised', () {
    final list = [
      _at(now.subtract(const Duration(days: 1))),
      _at(now.subtract(const Duration(days: 2))),
    ];
    expect(ProgressStore.currentStreak(list, now: now), 2);
  });

  test('streak is 0 after a missed day', () {
    final list = [_at(now.subtract(const Duration(days: 2)))];
    expect(ProgressStore.currentStreak(list, now: now), 0);
  });

  test('two sessions on the same day count as one streak day', () {
    final list = [_at(now), _at(now.subtract(const Duration(hours: 3)))];
    expect(ProgressStore.currentStreak(list, now: now), 1);
  });

  test('longest streak finds the best run', () {
    final start = DateTime(2026, 11, 1);
    final list = [
      for (var i = 0; i < 7; i++) _at(start.add(Duration(days: i))),
      _at(start.add(const Duration(days: 10))),
    ];
    expect(ProgressStore.longestStreak(list), 7);
  });

  test('minutes this week go to the right weekday, Monday first', () {
    final monday = DateTime(2026, 12, 14, 9);
    final list = [
      _at(monday, seconds: 600), // 10 min Monday
      _at(now, seconds: 300), // 5 min Wednesday
      _at(now, seconds: 120), // +2 min Wednesday
      _at(monday.subtract(const Duration(days: 1)), seconds: 900), // last week
    ];
    expect(ProgressStore.minutesThisWeek(list, now: now), [10, 0, 7, 0, 0, 0, 0]);
  });

  test('scenarios completed counts different ids and ignores free chats', () {
    final list = [
      _at(now, id: 'cafe'),
      _at(now, id: 'cafe'),
      _at(now, id: 'hotel'),
      _at(now), // free conversation
    ];
    expect(ProgressStore.scenariosCompleted(list), 2);
  });
}
