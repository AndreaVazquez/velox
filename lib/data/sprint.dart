import 'dart:math';

import '../core/format.dart';
import '../l10n/lang.dart';
import 'curriculum.dart';
import 'models.dart';
import 'techniques/util.dart';

enum SprintOp {
  add(T('Sumas', 'Addition'), '+'),
  sub(T('Restas', 'Subtraction'), '−'),
  mul(T('Multiplicaciones', 'Multiplication'), '×'),
  div(T('Divisiones', 'Division'), '÷'),
  sq(T('Cuadrados', 'Squares'), 'x²'),
  pct(T('Porcentajes', 'Percentages'), '%');

  const SprintOp(this._label, this.symbol);
  final T _label;
  final String symbol;

  String get label => _label.v;
}

enum SprintLevel {
  suave(
    T('Suave', 'Easy'),
    T('Sumas hasta 50, tablas hasta el 10, cuadrados hasta el 15 y el 10 o el 50 %',
        'Sums up to 50, times tables up to 10, squares up to 15, and 10% or 50%'),
  ),
  estandar(
    T('Estándar', 'Standard'),
    T('Sumas hasta 100, productos de 2–12 por 2–100, cuadrados hasta el 35 y porcentajes redondos',
        'Sums up to 100, products of 2–12 by 2–100, squares up to 35 and round percentages'),
  ),
  intenso(
    T('Intenso', 'Hard'),
    T('Tres cifras, productos de 3–19 por 11–99, cuadrados hasta el 99 y porcentajes como el 15 o el 35 %',
        'Three-digit sums, products of 3–19 by 11–99, squares up to 99 and percentages such as 15% or 35%'),
  );

  const SprintLevel(this._label, this._description);
  final T _label;
  final T _description;

  String get label => _label.v;
  String get description => _description.v;
}

/// Basic arithmetic, or exercises from the techniques of the course.
enum SprintKind { basic, techniques }

/// Technique drills drawn from every technique the user has practised.
const kPracticedSource = 'practiced';

const _basicOps = {SprintOp.add, SprintOp.sub, SprintOp.mul, SprintOp.div};

class SprintConfig {
  const SprintConfig({
    this.kind = SprintKind.basic,
    this.ops = _basicOps,
    this.level = SprintLevel.estandar,
    this.source = kPracticedSource,
    this.seconds = 60,
  });

  final SprintKind kind;

  /// Operations of a basic drill.
  final Set<SprintOp> ops;
  final SprintLevel level;

  /// Techniques of a technique drill: [kPracticedSource] or a module id.
  final String source;
  final int seconds;

  SprintConfig copyWith({
    SprintKind? kind,
    Set<SprintOp>? ops,
    SprintLevel? level,
    String? source,
    int? seconds,
  }) =>
      SprintConfig(
        kind: kind ?? this.kind,
        ops: ops ?? this.ops,
        level: level ?? this.level,
        source: source ?? this.source,
        seconds: seconds ?? this.seconds,
      );

  /// Stable identifier used to keep a record per configuration.
  String get key {
    if (kind == SprintKind.techniques) return 'techniques|$source|$seconds';
    final names = ops.map((o) => o.name).toList()..sort();
    return '${names.join('+')}|${level.name}|$seconds';
  }

  String get symbols => SprintOp.values.where(ops.contains).map((o) => o.symbol).join(' ');

  /// What the drill asks, without its length.
  String get shortSummary {
    if (kind == SprintKind.basic) return '$symbols · ${level.label}';
    final module = source == kPracticedSource ? null : maybeModule(source);
    return module == null
        ? tr('Técnicas practicadas', 'Practiced techniques')
        : tr('Técnicas del módulo ${module.number}', 'Module ${module.number} techniques');
  }

  String get summary => '$shortSummary · $seconds s';

  static SprintConfig? fromKey(String key) {
    final parts = key.split('|');
    if (parts.length != 3) return null;
    final seconds = int.tryParse(parts[2]);
    if (seconds == null) return null;
    if (parts[0] == 'techniques') {
      final source = parts[1];
      if (source != kPracticedSource && maybeModule(source) == null) return null;
      return SprintConfig(kind: SprintKind.techniques, source: source, seconds: seconds);
    }
    final ops = parts[0]
        .split('+')
        .map((n) => SprintOp.values.where((o) => o.name == n).firstOrNull)
        .whereType<SprintOp>()
        .toSet();
    final level = SprintLevel.values.where((l) => l.name == parts[1]).firstOrNull;
    if (ops.isEmpty || level == null) return null;
    return SprintConfig(ops: ops, level: level, seconds: seconds);
  }
}

/// One exercise of a basic drill.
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
    case SprintOp.sq:
      final n = switch (config.level) {
        SprintLevel.suave => rint(r, 4, 15),
        SprintLevel.estandar => rint(r, 11, 35),
        SprintLevel.intenso => nonRound(r, 21, 99),
      };
      question = '$n²';
      answer = n * n;
    case SprintOp.pct:
      // Bases are chosen so every answer is a whole number.
      final (p, b) = switch (config.level) {
        SprintLevel.suave => (pick(r, const [10, 50]), 10 * rint(r, 2, 30)),
        SprintLevel.estandar => (pick(r, const [10, 20, 25, 50, 75]), 20 * rint(r, 2, 50)),
        SprintLevel.intenso => chance(r, 0.3)
            ? (pick(r, const [12, 24]), 100 * rint(r, 1, 20))
            : (pick(r, const [5, 15, 30, 35, 45]), 20 * rint(r, 3, 50)),
      };
      question = '${fmtPct(p)} ${tr('de', 'of')} ${fmtInt(b)}';
      answer = p * b ~/ 100;
  }
  return Problem(
    techniqueId: 'sprint',
    question: question,
    answer: answer,
    answerText: fmtInt(answer),
  );
}

/// One exercise of a technique drill: a random technique of [pool], at the
/// level given for it.
Problem sprintTechniqueProblem(Random r, List<(Technique, int)> pool) {
  final (t, level) = pick(r, pool);
  return t.generate(r, level);
}
