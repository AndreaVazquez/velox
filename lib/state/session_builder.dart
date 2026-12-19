import 'dart:math';

import '../data/models.dart';

/// Generates [count] problems for one technique and level, avoiding repeats.
List<Problem> buildLessonSession(Random r, Technique t, int level,
    {int count = 10}) {
  return _unique(r, List.filled(count, (t, level)));
}

/// Interleaves several techniques so that consecutive problems differ, which
/// is what makes mixed practice effective.
List<Problem> buildMixedSession(Random r, List<(Technique, int)> items, int count) {
  if (items.isEmpty) return const [];
  final slots = [for (var i = 0; i < count; i++) items[i % items.length]]..shuffle(r);
  for (var i = 1; i < slots.length; i++) {
    if (slots[i].$1.id != slots[i - 1].$1.id) continue;
    for (var j = i + 1; j < slots.length; j++) {
      final fitsHere = slots[j].$1.id != slots[i - 1].$1.id;
      final fitsThere = j + 1 >= slots.length || slots[i].$1.id != slots[j + 1].$1.id;
      if (fitsHere && fitsThere) {
        final tmp = slots[i];
        slots[i] = slots[j];
        slots[j] = tmp;
        break;
      }
    }
  }
  return _unique(r, slots);
}

List<Problem> _unique(Random r, List<(Technique, int)> slots) {
  final seen = <String>{};
  final out = <Problem>[];
  for (final (t, level) in slots) {
    var p = t.generate(r, level);
    for (var tries = 0; tries < 20 && seen.contains(p.question); tries++) {
      p = t.generate(r, level);
    }
    seen.add(p.question);
    out.add(p);
  }
  return out;
}
