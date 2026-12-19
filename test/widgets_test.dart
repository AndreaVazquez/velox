import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velox/data/sprint.dart';

import 'helpers.dart';

/// The thumb of the "Nivel" control on the practice tab.
Finder get levelThumbFinder => find.descendant(
      of: find.ancestor(of: find.text('Suave'), matching: find.byType(Stack)).first,
      matching: find.byKey(const ValueKey('segmented-thumb')),
    );

AnimatedPositioned levelThumb(WidgetTester tester) => tester.widget<AnimatedPositioned>(levelThumbFinder);

Color thumbColor(WidgetTester tester) {
  final box = tester.widget<DecoratedBox>(
    find.descendant(
      of: find.ancestor(of: find.text('Suave'), matching: find.byType(Stack)).first,
      matching: find.byType(DecoratedBox),
    ).first,
  );
  return (box.decoration as BoxDecoration).color!;
}

void main() {
  setUpAll(loadAppFonts);

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('a segmented control slides one thumb without fading it (${mode.name})', (tester) async {
      final state = await freshState(clock: () => DateTime(2026, 12, 19, 12));
      state
        ..setThemeMode(mode)
        ..setLastSprint(const SprintConfig(ops: {SprintOp.add, SprintOp.mul, SprintOp.sq}));
      await pumpApp(tester, state);
      await tester.tap(find.text('Práctica'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Intenso'));
      await tester.pumpAndSettle();

      final from = levelThumb(tester).left!;
      final color = thumbColor(tester);
      await capture(tester, 'anim_${mode.name}_0');
      await tester.tap(find.text('Suave'));
      expect(state.lastSprint.level, SprintLevel.suave);

      // Mid-way the thumb is between the two options and keeps its colour.
      final rect = tester.getRect(levelThumbFinder);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 90));
      await capture(tester, 'anim_${mode.name}_1');
      final mid = tester.getRect(levelThumbFinder);
      expect(mid.left, lessThan(rect.left));
      expect(mid.left, greaterThan(rect.left - rect.width));
      expect(thumbColor(tester), color);
      await tester.pump(const Duration(milliseconds: 80));
      await capture(tester, 'anim_${mode.name}_2');
      await tester.pumpAndSettle();
      await capture(tester, 'anim_${mode.name}_3');
      expect(levelThumb(tester).left, 0);
      expect(from, greaterThan(0));

      // Toggling an operation mid-fade.
      await tester.tap(find.text('%'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 90));
      await capture(tester, 'anim_${mode.name}_ops');
      await tester.pumpAndSettle();
      expect(state.lastSprint.ops, contains(SprintOp.pct));
    });
  }
}
