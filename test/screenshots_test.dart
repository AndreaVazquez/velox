// Renders every screen to PNG for visual review:
//   SHOTS_DIR=/some/dir flutter test test/screenshots_test.dart
// Without SHOTS_DIR the test only checks that the screens build cleanly.
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velox/data/curriculum.dart';
import 'package:velox/data/models.dart';
import 'package:velox/data/sprint.dart';
import 'package:velox/data/techniques/atajos.dart';
import 'package:velox/l10n/lang.dart';
import 'package:velox/screens/learn_screen.dart';
import 'package:velox/screens/lesson_screen.dart';
import 'package:velox/screens/placement_screen.dart';
import 'package:velox/screens/practice_screen.dart';
import 'package:velox/screens/results_screen.dart';
import 'package:velox/screens/settings_screen.dart';
import 'package:velox/screens/sprint_screen.dart';
import 'package:velox/state/app_state.dart';
import 'package:velox/state/session.dart';
import 'package:velox/state/session_spec.dart';
import 'package:velox/widgets/common.dart';
import 'package:velox/widgets/keypad.dart';

import 'helpers.dart';

Future<void> frames(WidgetTester tester, [int ms = 800]) async {
  for (var t = 0; t < ms; t += 100) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

NavigatorState nav(WidgetTester tester) => tester.state<NavigatorState>(find.byType(Navigator).first);

SessionResult fakeSession(Random r, SessionMode mode, List<(Technique, int)> items,
    {required int clean, int total = 10, String? techniqueId, int? level}) {
  return SessionResult(
    mode: mode,
    techniqueId: techniqueId,
    level: level,
    elapsedMs: 90000,
    attempts: [
      for (var i = 0; i < total; i++)
        Attempt(
          problem: items[i % items.length].$1.generate(r, items[i % items.length].$2),
          given: '0',
          correct: i < clean,
          hinted: false,
          ms: 2200 + r.nextInt(4200),
        ),
    ],
  );
}

/// Six weeks of plausible practice ending on [today].
void seed(AppState state, void Function(DateTime) setDay, DateTime today) {
  final r = Random(7);
  var lesson = 0;
  var sprintScore = 17;
  for (var back = 44; back >= 1; back--) {
    final day = DateTime(today.year, today.month, today.day - back, 19);
    if (r.nextDouble() < 0.28) continue;
    setDay(day);
    if (lesson < 9) {
      final t = allTechniques[lesson];
      final level = state.progressOf(t.id).suggestedLevel;
      state.recordSession(fakeSession(r, SessionMode.lesson, [(t, level)],
          clean: 8 + r.nextInt(3), techniqueId: t.id, level: level));
      if (level >= 2 || r.nextDouble() < 0.35) lesson++;
    }
    if (r.nextDouble() < 0.5 && state.practicedTechniques.length > 1) {
      state.recordSession(fakeSession(
          r, SessionMode.review, [for (final t in state.practicedTechniques.take(3)) (t, 1)],
          clean: 9 + r.nextInt(4), total: 12));
    }
    if (r.nextDouble() < 0.45) {
      sprintScore = min(44, sprintScore + r.nextInt(4) - 1);
      state.recordSession(SessionResult(
        mode: SessionMode.sprint,
        elapsedMs: 60000,
        sprint: state.lastSprint,
        attempts: [
          for (var i = 0; i < sprintScore; i++)
            Attempt(
              problem: sprintProblem(r, state.lastSprint),
              given: '0',
              correct: true,
              hinted: false,
              ms: 60000 ~/ sprintScore,
            ),
        ],
      ));
    }
  }
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('screens', (tester) async {
    final today = DateTime(2026, 12, 19, 10, 30);
    var now = today;
    final state = await freshState(clock: () => now);

    await pumpApp(tester, state);
    await frames(tester, 1200);
    await capture(tester, '01_home_fresh');

    seed(state, (d) => now = d, today);
    now = today;
    state.recordSession(fakeSession(Random(3), SessionMode.lesson,
        [(allTechniques[9], 1)], clean: 9, techniqueId: allTechniques[9].id, level: 1));
    await frames(tester, 1200);
    await capture(tester, '02_home');

    await tester.tap(find.text('Lecciones'));
    await frames(tester);
    await capture(tester, '03_learn');

    // Lesson pages for "Multiplicar por 11".
    final t = multiplicarPorOnce;
    nav(tester).push(fadeRoute<void>(LessonScreen(technique: t)));
    await frames(tester, 1200);
    await capture(tester, '04_lesson_intro');
    await tester.tap(find.text('Continuar'));
    await frames(tester, 1000);
    await capture(tester, '05_lesson_rule');
    // Example 1 (43 × 11): the board before the first step and mid-way.
    await tester.tap(find.byType(AppButton));
    await frames(tester, 800);
    await capture(tester, '06a_example_start');
    await tester.tap(find.byType(AppButton));
    await frames(tester, 500);
    await tester.tap(find.byType(AppButton));
    await frames(tester, 600);
    await capture(tester, '06b_example_step');
    while (find.text('Siguiente ejemplo').evaluate().isEmpty) {
      await tester.tap(find.byType(AppButton));
      await frames(tester, 400);
    }
    // Example 2 (574 × 11), completed with its recap.
    await tester.tap(find.byType(AppButton));
    await frames(tester, 800);
    while (find.text('Continuar').evaluate().isEmpty) {
      await tester.tap(find.byType(AppButton));
      await frames(tester, 500);
    }
    await capture(tester, '06c_example_done');
    final pages = 2 + t.examples.length;
    for (var i = 0; i < 20 && find.textContaining('Empezar nivel').evaluate().isEmpty; i++) {
      await tester.tap(find.byType(AppButton));
      await frames(tester, 500);
      if (find.text('Por qué funciona').evaluate().isNotEmpty) {
        await capture(tester, '08_lesson_why');
      }
    }
    expect(pages, greaterThan(3));
    await capture(tester, '07_lesson_practice');
    nav(tester).pop();
    await frames(tester);

    // Practice: typing, hint and wrong answer.
    final problems = [porOnce(68), porOnce(574), porOnce(43)];
    nav(tester).push(fadeRoute<void>(PracticeScreen(
      spec: SessionSpec.lesson(t, 2),
      problems: problems,
    )));
    await frames(tester, 900);
    Future<void> key(String k) async {
      await tester.tap(find.descendant(of: find.byType(Keypad), matching: find.text(k)));
      await tester.pump(const Duration(milliseconds: 50));
    }

    await key('7');
    await key('4');
    await frames(tester, 300);
    await capture(tester, '09_practice_typing');
    await tester.tap(find.text('Pista'));
    await frames(tester, 400);
    await tester.tap(find.textContaining('Pista '));
    await frames(tester, 600);
    await capture(tester, '10_practice_hint');
    await key('0');
    await tester.tap(find.text('Comprobar'));
    await frames(tester, 900);
    await capture(tester, '11_practice_wrong');
    await tester.tap(find.text('Continuar'));
    await frames(tester, 500);
    for (final ch in '6314'.split('')) {
      await key(ch);
    }
    await frames(tester, 200);
    await capture(tester, '12_practice_correct');
    nav(tester).pop();
    await frames(tester);

    // Results after passing a level for the first time.
    final result = fakeSession(Random(5), SessionMode.lesson, [(t, 2)],
        clean: 9, techniqueId: t.id, level: 2);
    nav(tester).push(fadeRoute<void>(ResultsScreen(
      spec: SessionSpec.lesson(t, 2),
      result: result,
      outcome: const RecordOutcome(previousStars: 1, stars: 2, firstPass: true),
    )));
    await frames(tester, 1800);
    await capture(tester, '13_results');
    nav(tester).pop();
    await frames(tester);

    // A mix of selected and unselected operations shows the toggle states.
    state.setLastSprint(const SprintConfig(ops: {SprintOp.add, SprintOp.mul, SprintOp.sq}));
    await tester.tap(find.text('Práctica'));
    await frames(tester);
    await capture(tester, '14_practice_hub');

    nav(tester).push(fadeRoute<void>(SprintScreen(config: state.lastSprint)));
    await frames(tester, 1500);
    await capture(tester, '15_sprint_countdown');
    await frames(tester, 2600);
    await key('1');
    await frames(tester, 2000);
    await capture(tester, '16_sprint_running');
    await frames(tester, 62000);
    await capture(tester, '17_sprint_results');
    await tester.tap(find.text('Terminar'));
    await frames(tester);

    await tester.tap(find.text('Progreso'));
    await frames(tester, 1200);
    await capture(tester, '18_progress');
    await tester.ensureVisible(find.text('Contrarreloj'));
    await frames(tester, 600);
    await capture(tester, '19_progress_charts');

    state.attachReminders(FakeReminders());
    await state.setRemindersOn(true);
    nav(tester).push(fadeRoute<void>(const SettingsScreen()));
    await frames(tester);
    await capture(tester, '20_settings');
    nav(tester).pop();
    await frames(tester);

    // Placement test: intro, a question and the result.
    nav(tester).push(fadeRoute<void>(const PlacementScreen()));
    await frames(tester, 900);
    await capture(tester, '50_placement_intro');
    await tester.tap(find.text('Empezar'));
    await frames(tester, 600);
    PlacementScreenState placement() => tester.state<PlacementScreenState>(find.byType(PlacementScreen));
    final firstAnswer = placement().currentProblem!.answerText.replaceAll(RegExp('[^0-9,]'), '');
    await key(firstAnswer[0]);
    await frames(tester, 300);
    await capture(tester, '51_placement_question');
    for (final ch in firstAnswer.substring(1).split('')) {
      await key(ch);
    }
    await frames(tester, 900);
    for (var i = 0; i < 2; i++) {
      final answer = placement().currentProblem!.answerText.replaceAll(RegExp('[^0-9,]'), '');
      for (final ch in answer.split('')) {
        await key(ch);
      }
      await frames(tester, 900);
    }
    while (find.text('No lo sé').evaluate().isNotEmpty) {
      await tester.tap(find.text('No lo sé'));
      await frames(tester, 300);
    }
    await frames(tester, 600);
    await capture(tester, '52_placement_result');
    nav(tester).pop();
    await frames(tester);

    // Timed drill with techniques: settings, running and the review list.
    state.setLastSprint(const SprintConfig(kind: SprintKind.techniques, source: 'atajos'));
    await tester.tap(find.text('Práctica'));
    await frames(tester);
    await tester.ensureVisible(find.text('Qué técnicas'));
    await frames(tester, 600);
    await capture(tester, '53_hub_techniques');
    await tester.tap(find.text('Módulo 2 · Multiplicar con atajos'));
    await frames(tester, 700);
    await capture(tester, '53b_source_sheet');
    await tester.tap(find.text('Módulo 2 · Multiplicar con atajos').last);
    await frames(tester, 700);
    nav(tester).push(fadeRoute<void>(SprintScreen(config: state.lastSprint)));
    await frames(tester, 4200);
    SprintScreenState sprint() => tester.state<SprintScreenState>(find.byType(SprintScreen));
    for (var i = 0; i < 3; i++) {
      for (final ch in sprint().currentProblem.answerText.replaceAll(RegExp('[^0-9,]'), '').split('')) {
        await key(ch);
      }
      await frames(tester, 300);
    }
    await tester.tap(find.text('Pasar'));
    await frames(tester, 300);
    await key(sprint().currentProblem.answerText.replaceAll(RegExp('[^0-9,]'), '')[0]);
    await frames(tester, 300);
    await capture(tester, '54_sprint_techniques');
    await frames(tester, 62000);
    await tester.ensureVisible(find.text('Para revisar'));
    await frames(tester, 600);
    await capture(tester, '55_sprint_review');
    await tester.tap(find.text('Terminar'));
    await frames(tester);
    state.setLastSprint(const SprintConfig(ops: {SprintOp.add, SprintOp.mul, SprintOp.sq}));
    // The dark-mode captures below start on the Progress tab.
    await tester.tap(find.text('Progreso'));
    await frames(tester);

    // Dark mode.
    state.setThemeMode(ThemeMode.dark);
    await frames(tester, 900);
    await capture(tester, '21_dark_progress');
    await tester.tap(find.text('Práctica'));
    await frames(tester, 900);
    await capture(tester, '30_dark_practice_hub');
    await tester.tap(find.text('Hoy'));
    await frames(tester, 900);
    await capture(tester, '22_dark_home');
    nav(tester).push(fadeRoute<void>(PracticeScreen(
      spec: SessionSpec.review(),
      problems: [problems.first],
    )));
    await frames(tester, 900);
    await key('7');
    await key('3');
    await key('8');
    await tester.tap(find.text('Comprobar'));
    await frames(tester, 900);
    await capture(tester, '23_dark_practice_wrong');
    nav(tester).pop();
    await frames(tester);
    nav(tester).push(fadeRoute<void>(LessonScreen(technique: allTechniques[13])));
    await frames(tester, 1200);
    await capture(tester, '24_dark_lesson_intro');
    nav(tester).pop();
    await frames(tester);

    // A percentages lesson: the board in the middle of an example.
    state.setThemeMode(ThemeMode.light);
    nav(tester).push(fadeRoute<void>(LessonScreen(technique: techniqueById('precio_original'))));
    await frames(tester, 900);
    for (var i = 0; i < 4; i++) {
      await tester.tap(find.byType(AppButton));
      await frames(tester, 500);
    }
    await capture(tester, '26_percent_example');
    nav(tester).pop();
    await frames(tester);
    nav(tester).push(fadeRoute<void>(LessonScreen(technique: techniqueById('regla_tres'))));
    await frames(tester, 900);
    await capture(tester, '28_rule_of_three_intro');
    await tester.tap(find.byType(AppButton));
    await frames(tester, 600);
    await tester.tap(find.byType(AppButton));
    await frames(tester, 800);
    while (find.text('Siguiente ejemplo').evaluate().isEmpty) {
      await tester.tap(find.byType(AppButton));
      await frames(tester, 400);
    }
    await capture(tester, '29_rule_of_three_example');
    nav(tester).pop();
    await frames(tester);
    await tester.tap(find.text('Lecciones'));
    await frames(tester);
    await tester.scrollUntilVisible(
      find.textContaining('Porcentajes y proporciones', findRichText: true),
      400,
      scrollable: find.descendant(of: find.byType(LearnScreen), matching: find.byType(Scrollable)),
    );
    await tester.drag(
      find.descendant(of: find.byType(LearnScreen), matching: find.byType(Scrollable)),
      const Offset(0, -300),
    );
    await frames(tester, 600);
    await capture(tester, '27_learn_percentages');

    // Small phone.
    tester.view.physicalSize = const Size(375, 667) * 3;
    await frames(tester, 600);
    final descuentos = techniqueById('descuentos');
    nav(tester).push(fadeRoute<void>(PracticeScreen(
      spec: SessionSpec.lesson(descuentos, 2),
      problems: [descuentos.generate(Random(1), 2)],
    )));
    await frames(tester, 900);
    await tester.tap(find.text('Pista'));
    await frames(tester, 400);
    await capture(tester, '25_small_practice_hint');
    nav(tester).pop();
    await frames(tester);

    // The same app in English.
    tester.view.physicalSize = const Size(390, 844) * 3;
    state.setLanguage(Lang.en);
    await frames(tester, 900);
    await tester.tap(find.text('Today'));
    await frames(tester, 900);
    await capture(tester, '40_en_home');
    nav(tester).push(fadeRoute<void>(LessonScreen(technique: t)));
    await frames(tester, 1200);
    await capture(tester, '41_en_lesson_intro');
    await tester.tap(find.text('Continue'));
    await frames(tester, 900);
    await capture(tester, '42_en_lesson_rule');
    await tester.tap(find.byType(AppButton));
    await frames(tester, 600);
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byType(AppButton));
      await frames(tester, 500);
    }
    await capture(tester, '43_en_example_step');
    await tester.tap(find.text('Practice'));
    await frames(tester, 900);
    await capture(tester, '44_en_levels');
    nav(tester).pop();
    await frames(tester);
    final percent = techniqueById('precio_original');
    nav(tester).push(fadeRoute<void>(LessonScreen(technique: percent)));
    await frames(tester, 900);
    for (var i = 0; i < 6; i++) {
      await tester.tap(find.byType(AppButton));
      await frames(tester, 500);
    }
    await capture(tester, '45_en_percent_example');
    nav(tester).pop();
    await frames(tester);
    final change = techniqueById('complementos');
    nav(tester).push(fadeRoute<void>(PracticeScreen(
      spec: SessionSpec.lesson(change, 3),
      problems: [change.generate(Random(4), 3)],
    )));
    await frames(tester, 900);
    for (final k in ['6', '.', '4']) {
      await key(k);
    }
    await frames(tester, 300);
    await capture(tester, '46_en_practice_money');
    nav(tester).pop();
    await frames(tester);
    await tester.tap(find.text('Practice'));
    await frames(tester);
    await capture(tester, '47_en_practice_hub');
    await tester.tap(find.text('Progress'));
    await frames(tester, 900);
    await capture(tester, '48_en_progress');
    nav(tester).push(fadeRoute<void>(const SettingsScreen()));
    await frames(tester);
    await capture(tester, '49_en_settings');
    nav(tester).pop();
    await frames(tester);
    state.setLanguage(Lang.es);
    await frames(tester);
  });
}
