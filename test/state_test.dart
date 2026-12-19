import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:velox/data/curriculum.dart';
import 'package:velox/data/models.dart';
import 'package:velox/data/sprint.dart';
import 'package:velox/l10n/lang.dart';
import 'package:velox/state/app_state.dart';
import 'package:velox/state/reminders.dart';
import 'package:velox/state/session.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

SessionResult lessonResult(Technique t, int level, {required int clean, int total = 10}) =>
    SessionResult(
      mode: SessionMode.lesson,
      techniqueId: t.id,
      level: level,
      elapsedMs: 60000,
      attempts: [
        for (var i = 0; i < total; i++)
          Attempt(
            problem: t.examples.first,
            given: '0',
            correct: i < clean,
            hinted: false,
            ms: 3000,
          ),
      ],
    );

void main() {
  late DateTime now;
  late AppState state;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    now = DateTime(2026, 3, 27, 10);
    state = AppState(await SharedPreferences.getInstance(), clock: () => now);
  });

  test('passing a level awards a star and schedules a review for tomorrow', () {
    final t = allTechniques.first;
    final outcome = state.recordSession(lessonResult(t, 1, clean: 9));
    expect(outcome.firstPass, isTrue);
    expect(outcome.stars, 1);
    expect(state.starsFor(t.id), 1);
    expect(state.progressOf(t.id).box, 1);
    expect(state.daysUntilReview(t.id), 1);
    expect(state.dueTechniques, isEmpty);

    now = DateTime(2026, 3, 28, 9);
    expect(state.dueTechniques.map((x) => x.id), [t.id]);
  });

  test('failing a level gives no star and keeps the technique in box 1', () {
    final t = allTechniques[1];
    final outcome = state.recordSession(lessonResult(t, 1, clean: 4));
    expect(outcome.stars, 0);
    expect(state.progressOf(t.id).box, 1);
    expect(state.nextLesson?.id, allTechniques.first.id);
  });

  test('the box rises at most once per day and intervals grow', () {
    final t = allTechniques.first;
    state.recordSession(lessonResult(t, 1, clean: 10));
    state.recordSession(lessonResult(t, 2, clean: 10));
    expect(state.progressOf(t.id).box, 1, reason: 'same day');
    now = DateTime(2026, 3, 28, 10);
    state.recordSession(lessonResult(t, 3, clean: 10));
    expect(state.progressOf(t.id).box, 2);
    expect(state.daysUntilReview(t.id), 2);
    expect(state.starsFor(t.id), 3);
  });

  test('streaks count consecutive calendar days across a DST change', () {
    final t = allTechniques.first;
    // Daylight saving time starts in Spain on 29 March 2026.
    for (final day in [27, 28, 29, 30]) {
      now = DateTime(2026, 3, day, 20);
      state.recordSession(lessonResult(t, 1, clean: 8));
    }
    expect(state.currentStreak, 4);
    now = DateTime(2026, 3, 31, 8);
    expect(state.currentStreak, 4, reason: 'today not played yet');
    now = DateTime(2026, 4, 1, 8);
    expect(state.currentStreak, 0);
    expect(state.bestStreak, 4);
  });

  test('progress survives a reload', () async {
    final t = allTechniques[5];
    state.recordSession(lessonResult(t, 1, clean: 10));
    state.setDailyGoal(30);
    final reloaded = AppState(await SharedPreferences.getInstance(), clock: () => now);
    expect(reloaded.starsFor(t.id), 1);
    expect(reloaded.dailyGoal, 30);
    expect(reloaded.todayCorrect, 10);
    expect(reloaded.history, hasLength(1));
  });

  test('a review interleaves several practised techniques', () {
    for (final t in allTechniques.take(3)) {
      state.recordSession(lessonResult(t, 1, clean: 10));
    }
    now = DateTime(2026, 3, 28, 10);
    final problems = state.buildReview(Random(42));
    expect(problems, hasLength(kReviewLength));
    final ids = problems.map((p) => p.techniqueId).toList();
    expect(ids.toSet(), hasLength(3));
    for (var i = 1; i < ids.length; i++) {
      expect(ids[i], isNot(ids[i - 1]), reason: 'consecutive problems should differ');
    }
  });

  group('reminders', () {
    test('one a day at the chosen time, skipping today once it has passed', () {
      final morning = planReminders(now: DateTime(2026, 3, 27, 10), minutes: 19 * 60, practicedToday: false);
      expect(morning, hasLength(kReminderDays));
      expect(morning.first, DateTime(2026, 3, 27, 19));
      expect(morning[1], DateTime(2026, 3, 28, 19));

      final night = planReminders(now: DateTime(2026, 3, 27, 21), minutes: 19 * 60, practicedToday: false);
      expect(night.first, DateTime(2026, 3, 28, 19));

      final done = planReminders(now: DateTime(2026, 3, 27, 10), minutes: 19 * 60, practicedToday: true);
      expect(done.first, DateTime(2026, 3, 28, 19));
      expect(done, hasLength(kReminderDays - 1));
    });

    test('keep the wall-clock time across the change to summer time', () {
      // Spain moves the clocks forward on the night of 28 to 29 March 2026.
      final times = planReminders(now: DateTime(2026, 3, 27, 10), minutes: 8 * 60 + 30, practicedToday: true);
      expect(times.every((t) => t.hour == 8 && t.minute == 30), isTrue);
    });

    test('turning them on schedules, practising skips today and off cancels', () async {
      final fake = FakeReminders();
      state.attachReminders(fake);
      state.language = Lang.es;
      expect(await state.setRemindersOn(true), isTrue);
      expect(fake.scheduled.first, DateTime(2026, 3, 27, 19));
      expect(fake.firstTitle, isNotNull);

      state.recordSession(lessonResult(allTechniques.first, 1, clean: 9));
      await Future<void>.delayed(Duration.zero);
      expect(fake.scheduled.first, DateTime(2026, 3, 28, 19));

      state.setReminderMinutes(7 * 60 + 45);
      await Future<void>.delayed(Duration.zero);
      expect(fake.scheduled.first, DateTime(2026, 3, 28, 7, 45));

      await state.setRemindersOn(false);
      expect(fake.scheduled, isEmpty);
      expect(state.remindersOn, isFalse);
    });

    test('stay off when the system refuses notifications', () async {
      state.attachReminders(FakeReminders(granted: false));
      expect(await state.setRemindersOn(true), isFalse);
      expect(state.remindersOn, isFalse);
    });

    test('follow the language of the app', () async {
      final fake = FakeReminders();
      state.attachReminders(fake);
      state.language = Lang.en;
      await state.setRemindersOn(true);
      final english = fake.firstTitle;
      state.setLanguage(Lang.es);
      await Future<void>.delayed(Duration.zero);
      expect(fake.firstTitle, isNot(english));
      expect(['Hora de practicar', '¿Una ronda contrarreloj?', 'Tus repasos te esperan'], contains(fake.firstTitle));
    });
  });

  test('language and reminder settings survive a restart', () async {
    state.setLanguage(Lang.en);
    state.attachReminders(FakeReminders());
    await state.setRemindersOn(true);
    state.setReminderMinutes(21 * 60);
    final reloaded = AppState(await SharedPreferences.getInstance(), clock: () => now);
    expect(reloaded.language, Lang.en);
    expect(reloaded.lang, Lang.en);
    expect(reloaded.remindersOn, isTrue);
    expect(reloaded.reminderMinutes, 21 * 60);

    reloaded.setLanguage(null);
    final again = AppState(await SharedPreferences.getInstance(), clock: () => now);
    expect(again.language, isNull);
  });

  group('placement test', () {
    test('known techniques skip their lesson, start at level 2 and enter review', () {
      final first = allTechniques[0], second = allTechniques[1], third = allTechniques[2];
      state.recordPlacement({first.id: 2100, second.id: 3400});
      expect(state.placementDone, isTrue);
      expect(state.nextLesson?.id, third.id);
      expect(state.progressOf(first.id).placed, isTrue);
      expect(state.progressOf(first.id).suggestedLevel, 2);
      expect(state.progressOf(first.id).workingLevel, 2);
      expect(state.starsFor(first.id), 0, reason: 'stars are still earned by practising');
      expect(state.todayCorrect, 2);
      expect(state.currentStreak, 1);
      expect(state.dueTechniques, isEmpty);
      now = DateTime(2026, 3, 29, 9);
      expect(state.dueTechniques.map((t) => t.id), containsAll([first.id, second.id]));
    });

    test('a test with nothing known still counts as done and changes nothing else', () {
      state.recordPlacement({});
      expect(state.placementDone, isTrue);
      expect(state.nextLesson?.id, allTechniques.first.id);
      expect(state.hasPracticed, isFalse);
      expect(state.currentStreak, 0);
    });

    test('survives a restart and is cleared with the progress', () async {
      state.recordPlacement({allTechniques.first.id: 2000});
      final reloaded = AppState(await SharedPreferences.getInstance(), clock: () => now);
      expect(reloaded.placementDone, isTrue);
      expect(reloaded.progressOf(allTechniques.first.id).placed, isTrue);
      await reloaded.resetProgress();
      expect(reloaded.placementDone, isFalse);
      expect(reloaded.progressOf(allTechniques.first.id).placed, isFalse);
    });
  });

  group('timed drill', () {
    test('technique drills use the chosen module, or what has been practised', () {
      const byModule = SprintConfig(kind: SprintKind.techniques, source: 'cuadrados');
      expect(state.sprintTechniques(byModule).map((e) => e.$1.moduleId).toSet(), {'cuadrados'});

      const practiced = SprintConfig(kind: SprintKind.techniques);
      expect(state.sprintTechniques(practiced).map((e) => e.$1.moduleId).toSet(), {'sumas'},
          reason: 'nothing practised yet: module 1');

      final t = techniqueById('por_once');
      state.recordSession(lessonResult(t, 1, clean: 10));
      state.recordSession(lessonResult(t, 2, clean: 10));
      expect(state.sprintTechniques(practiced), [(t, 2)]);
    });

    test('configurations keep separate records and round-trip through their key', () {
      for (final c in const [
        SprintConfig(),
        SprintConfig(ops: {SprintOp.sq, SprintOp.pct}, level: SprintLevel.intenso, seconds: 180),
        SprintConfig(kind: SprintKind.techniques, source: 'proporciones', seconds: 120),
        SprintConfig(kind: SprintKind.techniques),
      ]) {
        expect(SprintConfig.fromKey(c.key)?.key, c.key);
      }
      expect(SprintConfig.fromKey('techniques|nope|60'), isNull);
      expect(SprintConfig.fromKey('add+div+mul+sub|estandar|60')?.ops, hasLength(4),
          reason: 'records saved by earlier versions still load');
    });
  });
}
