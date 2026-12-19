import 'dart:math';

import '../core/format.dart';
import '../l10n/lang.dart';
import 'models.dart';
import 'techniques/util.dart';

enum SprintOp {
  add(T('Sumas', 'Addition'), '+'),
  sub(T('Restas', 'Subtraction'), '−'),
  mul(T('Multiplicaciones', 'Multiplication'), '×'),
  div(T('Divisiones', 'Division'), '÷');

  const SprintOp(this._label, this.symbol);
  final T _label;
  final String symbol;

  String get label => _label.v;
}

enum SprintLevel {
  suave(T('Suave', 'Easy'), T('Sumas hasta 50 y tablas hasta el 10', 'Sums up to 50 and times tables up to 10')),
  estandar(
    T('Estándar', 'Standard'),
    T('Sumas hasta 100 y productos de 2–12 por 2–100', 'Sums up to 100 and products of 2–12 by 2–100'),
  ),
  intenso(
    T('Intenso', 'Hard'),
    T('Sumas de tres cifras y productos de 3–19 por 11–99', 'Three-digit sums and products of 3–19 by 11–99'),
  );

  const SprintLevel(this._label, this._description);
  final T _label;
  final T _description;

  String get label => _label.v;
  String get description => _description.v;
}

class SprintConfig {
  const SprintConfig({
    required this.ops,
    this.level = SprintLevel.estandar,
    this.seconds = 60,
  });

  final Set<SprintOp> ops;
  final SprintLevel level;
  final int seconds;

  /// Stable identifier used to keep a record per configuration.
  String get key {
    final names = ops.map((o) => o.name).toList()..sort();
    return '${names.join('+')}|${level.name}|$seconds';
  }

  String get symbols => SprintOp.values.where(ops.contains).map((o) => o.symbol).join(' ');

  String get summary => '$symbols · ${level.label} · $seconds s';

  String get shortSummary => '$symbols · ${level.label}';

  static SprintConfig? fromKey(String key) {
    final parts = key.split('|');
    if (parts.length != 3) return null;
    final ops = parts[0]
        .split('+')
        .map((n) => SprintOp.values.where((o) => o.name == n).firstOrNull)
        .whereType<SprintOp>()
        .toSet();
    final level = SprintLevel.values.where((l) => l.name == parts[1]).firstOrNull;
    final seconds = int.tryParse(parts[2]);
    if (ops.isEmpty || level == null || seconds == null) return null;
    return SprintConfig(ops: ops, level: level, seconds: seconds);
  }
}

Problem sprintProblem(Random r, SprintConfig config) {
  final op = pick(r, SprintOp.values.where(config.ops.contains).toList());
  final (addMin, addMax) = switch (config.level) {
    SprintLevel.suave => (2, 50),
    SprintLevel.estandar => (2, 100),
    SprintLevel.intenso => (100, 999),
  };
  final (aMin, aMax, bMin, bMax) = switch (config.level) {
    SprintLevel.suave => (2, 10, 2, 10),
    SprintLevel.estandar => (2, 12, 2, 100),
    SprintLevel.intenso => (3, 19, 11, 99),
  };
  late final String question;
  late final int answer;
  switch (op) {
    case SprintOp.add:
      final a = rint(r, addMin, addMax), b = rint(r, addMin, addMax);
      question = '${fmtInt(a)} + ${fmtInt(b)}';
      answer = a + b;
    case SprintOp.sub:
      final a = rint(r, addMin, addMax), b = rint(r, addMin, addMax);
      question = '${fmtInt(a + b)} − ${fmtInt(a)}';
      answer = b;
    case SprintOp.mul:
      final a = rint(r, aMin, aMax), b = rint(r, bMin, bMax);
      question = chance(r, 0.5) ? '$a × $b' : '$b × $a';
      answer = a * b;
    case SprintOp.div:
      final a = rint(r, aMin, aMax), b = rint(r, bMin, bMax);
      question = '${fmtInt(a * b)} ÷ $a';
      answer = b;
  }
  return Problem(
    techniqueId: 'sprint',
    question: question,
    answer: answer,
    answerText: fmtInt(answer),
  );
}
