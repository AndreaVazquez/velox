import 'package:flutter/material.dart';

import '../core/format.dart';
import '../data/models.dart';
import '../theme/app_theme.dart';

final _operatorSpaces = RegExp(r' ([=+−×÷]) ');
final _seconds = RegExp(r'(\d) s\b');
final _openingOperator = RegExp(r'\(([×÷−+]) ');

/// Keeps "15 %", "6,43 €", "4,2 s" and short equations such as "6 + 1 = 7"
/// together when the text wraps.
String typo(String s) => s
    .replaceAll(' %', '$kNbsp%')
    .replaceAll(' €', '$kNbsp€')
    .replaceAllMapped(_seconds, (m) => '${m[1]}${kNbsp}s')
    .replaceAllMapped(_operatorSpaces, (m) => '$kNbsp${m[1]}$kNbsp')
    .replaceAllMapped(_openingOperator, (m) => '(${m[1]}$kNbsp');

/// The problem with its answer, as markup: "43 × 11 = 473", or the "?" of
/// questions such as "? − 20 % = 48 €" filled in. The answer is the `<…>` part.
String solvedSource(Problem p) => p.question.contains('{?}')
    ? p.question.replaceFirst('{?}', '<${p.answerText}>')
    : '${p.question}[  =  ]<${p.answerText}>';

/// The problem before it is solved, with a muted "= ?" when needed.
String pendingSource(Problem p) =>
    p.question.contains('{?}') ? p.question : '${p.question}[  =  ?]';

/// Renders the markup used in questions and worked solutions:
/// `{x}` accent, `[x]` muted, `<x>` final result.
class MathText extends StatelessWidget {
  const MathText(
    this.source, {
    super.key,
    required this.style,
    this.textAlign = TextAlign.start,
    this.accent,
    this.strong,
  });

  final String source;
  final TextStyle style;
  final TextAlign textAlign;
  final Color? accent;
  final Color? strong;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Text.rich(
      TextSpan(
        children: spans(
          source,
          accent: TextStyle(color: accent ?? p.accent, fontWeight: FontWeight.w600),
          muted: TextStyle(color: p.textFaint),
          strong: TextStyle(color: strong ?? p.text, fontWeight: FontWeight.w700),
        ),
      ),
      style: style,
      textAlign: textAlign,
    );
  }

  static List<InlineSpan> spans(
    String source, {
    required TextStyle accent,
    required TextStyle muted,
    required TextStyle strong,
  }) {
    const closers = {'{': '}', '[': ']', '<': '>'};
    final text = typo(source);
    final out = <InlineSpan>[];
    final plain = StringBuffer();
    var i = 0;
    while (i < text.length) {
      final ch = text[i];
      final close = closers[ch];
      final end = close == null ? -1 : text.indexOf(close, i + 1);
      if (close != null && end > i) {
        if (plain.isNotEmpty) {
          out.add(TextSpan(text: plain.toString()));
          plain.clear();
        }
        final inner = text.substring(i + 1, end);
        final style = switch (ch) {
          '{' => accent,
          '[' => muted,
          _ => strong,
        };
        out.add(TextSpan(text: inner, style: style));
        i = end + 1;
      } else {
        plain.write(ch);
        i++;
      }
    }
    if (plain.isNotEmpty) out.add(TextSpan(text: plain.toString()));
    return out;
  }

  /// The visible text without markup, for semantics and tests.
  static String plain(String source) =>
      typo(source).replaceAll(RegExp(r'[{}\[\]<>]'), '');
}
