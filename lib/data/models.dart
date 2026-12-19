import 'dart:math';

import '../l10n/lang.dart';

/// One line of a worked solution.
///
/// [math] uses a tiny markup understood by `MathText`:
/// `{x}` highlights x in the accent colour, `[x]` mutes it and `<x>` marks
/// the final result.
class SolutionStep {
  const SolutionStep(this.text, [this.math]);

  final String text;
  final String? math;
}

class Problem {
  const Problem({
    required this.techniqueId,
    required this.question,
    required this.answer,
    required this.answerText,
    this.steps = const [],
    this.prompt,
    this.decimalInput = false,
    this.suffix,
  });

  final String techniqueId;

  /// What is shown in large type. Accepts the same markup as [SolutionStep.math].
  final String question;

  /// Optional sentence shown above the question.
  final String? prompt;

  final num answer;
  final String answerText;
  final List<SolutionStep> steps;

  /// Whether the keypad offers a decimal separator. It depends on the
  /// technique and level, not on the answer, so the keypad gives nothing away.
  final bool decimalInput;

  /// Unit shown after the typed answer, such as "€".
  final String? suffix;
}

typedef ProblemGenerator = Problem Function(Random rng, int level);

/// A mental-math method with its lesson, worked examples and generator.
///
/// Texts are bilingual ([T]) and resolved when read, so the lesson follows
/// the language the user has chosen.
class Technique {
  Technique({
    required this.id,
    required this.moduleId,
    required this.symbol,
    required T title,
    required T tagline,
    required T intro,
    required List<T> rule,
    required List<Problem> Function() examples,
    required T why,
    required List<T> whyMath,
    required List<T> sources,
    required List<T> levels,
    required this.targetSeconds,
    required this.generate,
    T? tip,
  })  : assert(levels.length == 3 && targetSeconds.length == 3),
        _title = title,
        _tagline = tagline,
        _intro = intro,
        _rule = rule,
        _examples = examples,
        _why = why,
        _whyMath = whyMath,
        _sources = sources,
        _levels = levels,
        _tip = tip;

  final String id;
  final String moduleId;

  /// Short glyph shown in the badge ("×11", "x²", "%").
  final String symbol;
  final List<double> targetSeconds;
  final ProblemGenerator generate;

  final T _title;
  final T _tagline;
  final T _intro;
  final List<T> _rule;
  final List<Problem> Function() _examples;
  final T _why;
  final List<T> _whyMath;
  final List<T> _sources;
  final List<T> _levels;
  final T? _tip;
  final Map<Lang, List<Problem>> _exampleCache = {};

  String get title => _title.v;
  String get tagline => _tagline.v;
  String get intro => _intro.v;
  List<String> get rule => [for (final r in _rule) r.v];
  String get why => _why.v;
  List<String> get whyMath => [for (final m in _whyMath) m.v];
  List<String> get sources => [for (final s in _sources) s.v];

  /// Names of the three difficulty levels.
  List<String> get levels => [for (final l in _levels) l.v];
  String? get tip => _tip?.v;

  /// The worked examples, built in the current language.
  List<Problem> get examples => _exampleCache.putIfAbsent(currentLang, _examples);
}

class Module {
  const Module({
    required this.id,
    required this.number,
    required T title,
    required T description,
    required this.hue,
    required this.techniques,
  })  : _title = title,
        _description = description;

  final String id;
  final int number;
  final T _title;
  final T _description;

  /// Index into the palette's module hues.
  final int hue;
  final List<Technique> techniques;

  String get title => _title.v;
  String get description => _description.v;
}
