import 'dart:math';
import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:velox/core/format.dart';
import 'package:velox/data/curriculum.dart';
import 'package:velox/data/models.dart';
import 'package:velox/data/sprint.dart';
import 'package:velox/l10n/lang.dart';

/// Evaluates the question text directly, independently of the technique.
/// Questions are first brought to one canonical form ("€12", "15%", "of",
/// decimal point) so the same parser serves both languages.
num? evaluate(Problem p) {
  var q = p.question
      .replaceAll(kThinSpace, '')
      .replaceAll(kNbsp, ' ')
      .replaceAll(RegExp(r'[{}\[\]<>]'), '');
  if (isEnglish) {
    q = q.replaceAllMapped(RegExp(r'(\d),(?=\d{3})'), (m) => m[1]!);
  } else {
    q = q
        .replaceAllMapped(RegExp(r'(\d),(\d)'), (m) => '${m[1]}.${m[2]}')
        .replaceAllMapped(RegExp(r'([\d.]+) €'), (m) => '€${m[1]}')
        .replaceAll(' %', '%')
        .replaceAll(' de ', ' of ');
  }
  num n(String s) => num.parse(s);
  final bin = RegExp(r'^(\d+) ([+−×÷]) (\d+)$').firstMatch(q);
  if (bin != null) {
    final a = int.parse(bin.group(1)!), b = int.parse(bin.group(3)!);
    return switch (bin.group(2)) {
      '+' => a + b,
      '−' => a - b,
      '×' => a * b,
      _ => a / b,
    };
  }
  final sq = RegExp(r'^(\d+)²$').firstMatch(q);
  if (sq != null) {
    final v = int.parse(sq.group(1)!);
    return v * v;
  }
  final pct = RegExp(r'^([\d.]+)% of (\d+)$').firstMatch(q);
  if (pct != null) return n(pct.group(1)!) * n(pct.group(2)!) / 100;
  final money = RegExp(r'^€(\d+) − €(\d+)\.(\d\d)$').firstMatch(q);
  if (money != null) {
    final pay = int.parse(money.group(1)!) * 100;
    final price = int.parse(money.group(2)!) * 100 + int.parse(money.group(3)!);
    return (pay - price) / 100;
  }
  final change = RegExp(r'^€(\d+) ([−+]) (\d+)%$').firstMatch(q);
  if (change != null) {
    final sign = change.group(2) == '+' ? 1 : -1;
    return n(change.group(1)!) * (100 + sign * n(change.group(3)!)) / 100;
  }
  final inverse = RegExp(r'^\? ([−+]) (\d+)% = €(\d+)$').firstMatch(q);
  if (inverse != null) {
    final sign = inverse.group(1) == '+' ? 1 : -1;
    return n(inverse.group(3)!) * 100 / (100 + sign * n(inverse.group(2)!));
  }
  final share = RegExp(r'^(\d+) of (\d+)$').firstMatch(q);
  if (share != null) return n(share.group(1)!) * 100 / n(share.group(2)!);
  final fraction = RegExp(r'^(\d+)/(\d+)$').firstMatch(q);
  if (fraction != null) return n(fraction.group(1)!) * 100 / n(fraction.group(2)!);
  final ratio = RegExp(r'^(\d+) → €?([\d.]+)(?: g)?\s+(\d+) → \?$').firstMatch(q);
  if (ratio != null) return n(ratio.group(2)!) / n(ratio.group(1)!) * n(ratio.group(3)!);
  return null;
}

/// Words and letters that betray an untranslated Spanish string.
final _spanish = RegExp(r"[áéíóúñ¿¡]|\b(de|el|la|los|las|que|con|por|una|del|es|en|pero|para)\b");

/// Every text a lesson and its exercises show, except the source titles.
Iterable<String> _lessonTexts(Technique t) sync* {
  yield t.title;
  yield t.tagline;
  yield t.intro;
  yield* t.rule;
  yield t.why;
  yield* t.whyMath;
  if (t.tip != null) yield t.tip!;
  yield* t.levels;
  final rng = Random(1);
  for (final p in [...t.examples, for (var l = 1; l <= 3; l++) for (var i = 0; i < 40; i++) t.generate(rng, l)]) {
    yield p.question;
    if (p.prompt != null) yield p.prompt!;
    for (final s in p.steps) {
      yield s.text;
      if (s.math != null) yield s.math!;
    }
  }
}

void main() {
  test('the curriculum has unique ids and three levels per technique', () {
    final ids = allTechniques.map((t) => t.id).toSet();
    expect(ids.length, allTechniques.length);
    expect(allTechniques.length, 25);
    for (final t in allTechniques) {
      expect(t.examples, hasLength(2), reason: '${t.id}: two guided examples');
      expect(t.rule.length, inInclusiveRange(2, 4), reason: t.id);
    }
  });

  for (final lang in Lang.values) {
    group(lang.name, () {
      setUp(() => currentLang = lang);

      for (final t in allTechniques) {
        group(t.id, () {
          test('examples are consistent', () {
            for (final e in t.examples) {
              expect(e.techniqueId, t.id);
              expect(e.steps, isNotEmpty);
              final direct = evaluate(e);
              if (direct != null && !e.question.contains('÷ 9')) {
                expect(sameValue(direct, e.answer), isTrue,
                    reason: '${e.question} → ${e.answer}');
              }
            }
          });

          for (var level = 1; level <= 3; level++) {
            test('level $level generates valid problems', () {
              final rng = Random(level * 7919 + t.id.hashCode);
              final seen = <String>{};
              for (var i = 0; i < 1500; i++) {
                // `check` asserts inside every builder verify the method itself.
                final p = t.generate(rng, level);
                seen.add(p.question);
                expect(p.techniqueId, t.id);
                expect(p.steps, isNotEmpty);
                expect(p.answer >= 0, isTrue, reason: p.question);
                expect(p.answerText, isNotEmpty);
                if (!p.decimalInput) {
                  expect(p.answer, isA<int>(), reason: '${p.question} → ${p.answer}');
                }
                if (t.id == 'prueba_nueve') {
                  if (level == 1) {
                    final n = int.parse(p.question.split(' ÷').first.replaceAll(RegExp(r'\D'), ''));
                    expect(p.answer, n % 9);
                  } else {
                    expect(p.answer, inInclusiveRange(1, 8));
                  }
                  continue;
                }
                final direct = evaluate(p);
                expect(direct, isNotNull, reason: 'Unparsed question ${p.question}');
                expect(sameValue(direct!, p.answer), isTrue,
                    reason: '${p.question} → ${p.answer}, expected $direct');
                // The typed answer must round-trip through the keypad format.
                final typed = p.answerText.replaceAll(RegExp('[^0-9$kDecimal]'), '');
                expect(sameValue(parseTyped(typed)!, p.answer), isTrue, reason: typed);
              }
              expect(seen.length, greaterThan(5), reason: 'Too little variety');
            });
          }
        });
      }

      if (lang == Lang.en) {
        for (final t in allTechniques) {
          test('${t.id} has no Spanish left in English', () {
            for (final text in _lessonTexts(t)) {
              expect(_spanish.hasMatch(text), isFalse, reason: '${t.id}: "$text"');
            }
          });
        }
      }
    });
  }

  for (final lang in Lang.values) {
    test('sprint problems are correct for every configuration (${lang.name})', () {
      currentLang = lang;
      addTearDown(() => currentLang = Lang.es);
      final rng = Random(42);
      final seen = <SprintOp, int>{};
      for (final level in SprintLevel.values) {
        for (final op in SprintOp.values) {
          final config = SprintConfig(ops: {op}, level: level);
          for (var i = 0; i < 400; i++) {
            final p = sprintProblem(rng, config);
            final direct = evaluate(p);
            expect(direct, isNotNull, reason: 'Unparsed ${p.question}');
            expect(sameValue(direct!, p.answer), isTrue, reason: p.question);
            expect(p.answer, isA<int>(), reason: p.question);
            seen[op] = (seen[op] ?? 0) + 1;
          }
        }
      }
      expect(seen.keys.toSet(), SprintOp.values.toSet());
    });
  }

  test('sprint problems are correct for every configuration', () {
    final rng = Random(42);
    for (final level in SprintLevel.values) {
      final config = SprintConfig(ops: SprintOp.values.toSet(), level: level);
      for (var i = 0; i < 2000; i++) {
        final p = sprintProblem(rng, config);
        expect(sameValue(evaluate(p)!, p.answer), isTrue, reason: p.question);
        expect(p.answer, isA<int>());
      }
      expect(SprintConfig.fromKey(config.key)?.key, config.key);
    }
  });

  test('number formatting follows Spanish conventions', () {
    currentLang = Lang.es;
    expect(fmtInt(4582), '4582');
    expect(fmtInt(13225), '13${kThinSpace}225');
    expect(fmtInt(1063827), '1${kThinSpace}063${kThinSpace}827');
    expect(fmtInt(-12), '−12');
    expect(fmtNum(46.8), '46,8');
    expect(fmtNum(1.88), '1,88');
    expect(fmtNum(normalize(47.0)), '47');
    expect(fmtMoney(643), '6,43$kNbsp€');
    expect(fmtTyped('15286'), '15${kThinSpace}286');
    expect(fmtTyped('1528,6'), '1528,6');
    expect(parseTyped('46,8'), 46.8);
    expect(parseTyped(','), isNull);
  });

  test('number formatting follows English conventions', () {
    currentLang = Lang.en;
    addTearDown(() => currentLang = Lang.es);
    expect(fmtInt(4582), '4,582');
    expect(fmtInt(1063827), '1,063,827');
    expect(fmtInt(999), '999');
    expect(fmtNum(46.8), '46.8');
    expect(fmtPct(15), '15%');
    expect(fmtPct(12.5), '12.5%');
    expect(fmtEuro(80), '€80');
    expect(fmtMoney(643), '€6.43');
    expect(fmtMoney(123456), '€1,234.56');
    expect(fmtTyped('15286'), '15,286');
    expect(fmtTyped('1528,6'), '1,528.6');
    expect(parseTyped('46,8'), 46.8);
    expect(spellCount(2), 'two');
  });

  test('the device language picks the content language', () {
    expect(langForLocales(const [Locale('es', 'MX')]), Lang.es);
    expect(langForLocales(const [Locale('ca')]), Lang.es);
    expect(langForLocales(const [Locale('fr'), Locale('es')]), Lang.es);
    expect(langForLocales(const [Locale('en', 'GB')]), Lang.en);
    expect(langForLocales(const [Locale('de')]), Lang.en);
  });
}
