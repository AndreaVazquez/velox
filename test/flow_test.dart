import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quickcalc/core/format.dart';
import 'package:quickcalc/data/curriculum.dart';
import 'package:quickcalc/data/models.dart';
import 'package:quickcalc/l10n/lang.dart';
import 'package:quickcalc/screens/practice_screen.dart';
import 'package:quickcalc/widgets/keypad.dart';

import 'helpers.dart';

Future<void> typeOnKeypad(WidgetTester tester, String text) async {
  for (final ch in text.split('')) {
    await tester.tap(find.descendant(of: find.byType(Keypad), matching: find.text(ch)));
    await tester.pump(const Duration(milliseconds: 30));
  }
}

/// What to type for [p]: its digits and the decimal separator of the language.
String typed(Problem p) => p.answerText.replaceAll(RegExp('[^0-9$kDecimal]'), '');

/// Pumps several frames: a pushed route is offstage during its first frame.
Future<void> frames(WidgetTester tester, [int ms = 600]) async {
  for (var t = 0; t < ms; t += 100) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> tapText(WidgetTester tester, String text) async {
  final finder = find.text(text).first;
  await tester.ensureVisible(finder);
  await tester.pump(const Duration(milliseconds: 100));
  await tester.tap(finder);
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('a full lesson: read, practise, pass level 1 and move on', (tester) async {
    final state = await freshState(clock: () => DateTime(2026, 12, 19, 10));
    await pumpApp(tester, state);

    final first = allTechniques.first;
    expect(find.text('Buenos días'), findsOneWidget);
    expect(find.text(first.title), findsWidgets);

    await tapText(tester, 'Empezar la lección');
    await frames(tester, 600);
    expect(find.text(first.intro), findsOneWidget);

    // The first worked example reveals its steps one by one.
    await tapText(tester, 'Continuar');
    await frames(tester, 600);
    await tapText(tester, 'Continuar');
    await frames(tester, 600);
    expect(find.text('Ejemplo 1 de 2'), findsOneWidget);
    await tapText(tester, 'Ver el primer paso');
    await frames(tester, 500);
    expect(find.text('Siguiente paso'), findsOneWidget);
    expect(find.text('Paso 1 de ${first.examples.first.steps.length}'), findsOneWidget);
    // Going back hides the step again.
    await tester.tap(find.byTooltip('Atrás'));
    await frames(tester, 500);
    expect(find.text('Ver el primer paso'), findsOneWidget);
    // Swiping no longer skips the worked example.
    await tester.fling(find.byType(PageView), const Offset(-400, 0), 1500);
    await frames(tester, 500);
    expect(find.text('Ver el primer paso'), findsOneWidget);

    await tapText(tester, 'Practicar');
    await frames(tester, 700);
    await tapText(tester, 'Empezar nivel 1');
    await frames(tester, 700);

    final problems = tester.widget<PracticeScreen>(find.byType(PracticeScreen)).problems;
    expect(problems, hasLength(10));
    for (var i = 0; i < problems.length; i++) {
      if (i == 3) {
        // One deliberate mistake: the solution panel appears.
        await typeOnKeypad(tester, '1');
        await tapText(tester, 'Comprobar');
        await frames(tester, 400);
        expect(find.text('Solución'), findsOneWidget);
        await tapText(tester, 'Continuar');
        await frames(tester, 400);
        continue;
      }
      await typeOnKeypad(tester, typed(problems[i]));
      await frames(tester, 700);
    }
    await frames(tester, 1000);

    expect(find.text('Nivel superado'), findsOneWidget);
    expect(find.text('9/10'), findsOneWidget);
    expect(state.starsFor(first.id), 1);

    await tapText(tester, 'Terminar');
    await frames(tester, 1000);
    expect(find.text('Buenos días'), findsOneWidget);
    expect(find.text(allTechniques[1].title), findsWidgets);
    expect(state.todayCorrect, 9);
  });

  testWidgets('the tabs open and the sprint counts down, runs and ends', (tester) async {
    final state = await freshState(clock: () => DateTime(2026, 12, 19, 18));
    await pumpApp(tester, state);
    expect(find.text('Buenas tardes'), findsOneWidget);

    await tapText(tester, 'Lecciones');
    await frames(tester, 400);
    expect(find.textContaining('Sumar y restar', findRichText: true), findsOneWidget);

    await tapText(tester, 'Progreso');
    await frames(tester, 400);
    expect(find.text('Actividad'), findsOneWidget);

    await tapText(tester, 'Práctica');
    await frames(tester, 400);
    await tapText(tester, 'Empezar');
    await frames(tester, 500);
    expect(find.text('Prepárate'), findsOneWidget);
    await frames(tester, 3400);
    expect(find.text('Pasar'), findsOneWidget);
    await tapText(tester, 'Pasar');
    await tester.pump(const Duration(milliseconds: 100));
    // Let the minute run out.
    await frames(tester, 62000);
    expect(find.text('Otra vez'), findsOneWidget);
    await tapText(tester, 'Terminar');
    await frames(tester, 1000);
    expect(state.history.single.sprintKey, state.lastSprint.key);
  });

  testWidgets('the app in English: a lesson, a level with euros and the settings', (tester) async {
    final state = await freshState(clock: () => DateTime(2026, 12, 19, 18), lang: Lang.en);
    final reminders = FakeReminders();
    state.attachReminders(reminders);
    await pumpApp(tester, state);
    expect(find.text('Good afternoon'), findsOneWidget);
    expect(find.text('Saturday, December 19'), findsOneWidget);
    expect(find.text('Adding from left to right'), findsWidgets);

    await tapText(tester, 'Lessons');
    await frames(tester, 400);
    expect(find.text('25 techniques · 6 modules'), findsOneWidget);

    // Complements, level 3: giving change, typed with a decimal point.
    final t = techniqueById('complementos');
    await tapText(tester, t.title);
    await frames(tester, 700);
    expect(find.text('Module 1 · Addition and subtraction'), findsOneWidget);
    await tapText(tester, 'Practice');
    await frames(tester, 700);
    expect(find.text('Choose a level'), findsOneWidget);
    expect(find.text('Up next'), findsOneWidget);
    await tapText(tester, 'Giving change');
    await frames(tester, 300);
    await tapText(tester, 'Start level 3');
    await frames(tester, 700);
    final problems = tester.widget<PracticeScreen>(find.byType(PracticeScreen)).problems;
    expect(problems.first.prompt, startsWith('You pay with a €'));
    expect(find.text('.'), findsOneWidget, reason: 'the decimal key shows a point');
    for (final p in problems) {
      await typeOnKeypad(tester, typed(p));
      await frames(tester, 700);
    }
    await frames(tester, 1000);
    expect(find.text('Level passed'), findsOneWidget);
    expect(find.text('10/10'), findsOneWidget);
    await tapText(tester, 'Done');
    await frames(tester, 800);

    // Switching to Spanish changes the interface and the content at once.
    await tapText(tester, 'Progress');
    await frames(tester, 400);
    await tester.tap(find.byTooltip('Settings'));
    await frames(tester, 700);
    expect(find.text('Daily reminder'), findsOneWidget);
    await tester.tap(find.byType(Switch).first);
    await frames(tester, 400);
    expect(state.remindersOn, isTrue);
    // Practised today, so the first reminder is tomorrow at seven in the evening.
    expect(reminders.scheduled.first, DateTime(2026, 12, 20, 19));
    expect(find.textContaining('At 7:00'), findsOneWidget);
    await tapText(tester, 'Español');
    await frames(tester, 600);
    expect(find.text('Idioma'), findsOneWidget);
    expect(state.language, Lang.es);
    expect(t.title, 'Complementos a 100 y a 1000');
  });
}
