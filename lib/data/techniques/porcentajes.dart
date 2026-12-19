import 'dart:math';

import '../../core/format.dart';
import '../../l10n/lang.dart';
import '../models.dart';
import 'util.dart';

String _f(num v) => fmtNum(normalize(v.toDouble()));
String _pc(num p) => fmtPct(normalize(p.toDouble()));
String _eur(num v) => fmtEuro(normalize(v.toDouble()));
String get _of => tr('de', 'of');

/// Money for word problems: whole euros without decimals, otherwise cents.
String _money(num v) {
  final n = normalize(v.toDouble());
  return n is int ? fmtEuro(n) : fmtMoney((v * 100).round());
}

// ─── The building blocks: p % of b from the 10 %, the half and the 1 % ──────

/// Steps that compute [p] % of [b]. When [closing] is false the last value is
/// highlighted as an intermediate result instead of the final one.
(List<SolutionStep>, num) percentRoute(int p, int b, {bool closing = true}) {
  String fin(num v) => closing ? '<${_f(v)}>' : '{${_f(v)}}';
  String mid(num v) => '{${_f(v)}}';
  final bs = fmtInt(b);
  final ten = b / 10;
  final half = b / 2;
  final one = b / 100;
  final tenText = tr('${_pc(10)}: divide entre 10.', '${_pc(10)}: divide by 10.');
  final oneText = tr('${_pc(1)}: divide entre 100.', '${_pc(1)}: divide by 100.');
  final tenStep = SolutionStep(tenText, '$bs ÷ 10 = ${mid(ten)}');
  final halfStep = SolutionStep(tr('${_pc(50)}: la mitad.', '${_pc(50)}: half.'), '$bs ÷ 2 = ${mid(half)}');
  final fiveText = tr('${_pc(5)} es la mitad del ${_pc(10)}.', '${_pc(5)} is half of ${_pc(10)}.');
  final fiveStep = SolutionStep(fiveText, '${_f(ten)} ÷ 2 = ${mid(ten / 2)}');
  String sum(List<num> ps, num total) => '${_pc(total)} = ${ps.map(_pc).join(' + ')}.';
  switch (p) {
    case 1:
      return ([SolutionStep(oneText, '$bs ÷ 100 = ${fin(one)}')], one);
    case 2:
      return (
        [
          SolutionStep(oneText, '$bs ÷ 100 = ${mid(one)}'),
          SolutionStep(tr('${_pc(2)} es el doble.', '${_pc(2)} is double that.'), '${_f(one)} × 2 = ${fin(one * 2)}'),
        ],
        one * 2,
      );
    case 5:
      return ([tenStep, SolutionStep(fiveText, '${_f(ten)} ÷ 2 = ${fin(ten / 2)}')], ten / 2);
    case 10:
      return ([SolutionStep(tenText, '$bs ÷ 10 = ${fin(ten)}')], ten);
    case 15:
      return (
        [
          tenStep,
          fiveStep,
          SolutionStep(sum([10, 5], 15), '${_f(ten)} + ${_f(ten / 2)} = ${fin(ten * 1.5)}'),
        ],
        ten * 1.5,
      );
    case 21:
      return (
        [
          tenStep,
          SolutionStep(tr('${_pc(20)} es el doble del ${_pc(10)}.', '${_pc(20)} is double ${_pc(10)}.'),
              '${_f(ten)} × 2 = ${mid(ten * 2)}'),
          SolutionStep(oneText, '$bs ÷ 100 = ${mid(one)}'),
          SolutionStep(sum([20, 1], 21), '${_f(ten * 2)} + ${_f(one)} = ${fin(ten * 2 + one)}'),
        ],
        ten * 2 + one,
      );
    case 25:
      return (
        [
          halfStep,
          SolutionStep(tr('${_pc(25)}: otra vez la mitad.', '${_pc(25)}: half again.'), '${_f(half)} ÷ 2 = ${fin(half / 2)}'),
        ],
        half / 2,
      );
    case 50:
      return ([SolutionStep(tr('${_pc(50)} es la mitad.', '${_pc(50)} is half.'), '$bs ÷ 2 = ${fin(half)}')], half);
    case 55:
      return (
        [
          halfStep,
          tenStep,
          fiveStep,
          SolutionStep(sum([50, 5], 55), '${_f(half)} + ${_f(ten / 2)} = ${fin(half + ten / 2)}'),
        ],
        half + ten / 2,
      );
    case 75:
      final quarter = half / 2;
      return (
        [
          halfStep,
          SolutionStep(tr('${_pc(25)}: la mitad de la mitad.', '${_pc(25)}: half of half.'),
              '${_f(half)} ÷ 2 = ${mid(quarter)}'),
          SolutionStep(sum([50, 25], 75), '${_f(half)} + ${_f(quarter)} = ${fin(half + quarter)}'),
        ],
        half + quarter,
      );
    case 90:
      return (
        [
          tenStep,
          SolutionStep(tr('${_pc(90)} es el total menos el ${_pc(10)}.', '${_pc(90)} is the whole minus ${_pc(10)}.'),
              '$bs − ${_f(ten)} = ${fin(b - ten)}'),
        ],
        b - ten,
      );
    case 95:
      return (
        [
          tenStep,
          fiveStep,
          SolutionStep(tr('${_pc(95)} es el total menos el ${_pc(5)}.', '${_pc(95)} is the whole minus ${_pc(5)}.'),
              '$bs − ${_f(ten / 2)} = ${fin(b - ten / 2)}'),
        ],
        b - ten / 2,
      );
    case 125:
      final quarter = b / 4;
      return (
        [
          SolutionStep(tr('${_pc(25)}: un cuarto.', '${_pc(25)}: a quarter.'), '$bs ÷ 4 = ${mid(quarter)}'),
          SolutionStep(sum([100, 25], 125), '$bs + ${_f(quarter)} = ${fin(b + quarter)}'),
        ],
        b + quarter,
      );
    case 150:
      return ([halfStep, SolutionStep(sum([100, 50], 150), '$bs + ${_f(half)} = ${fin(b + half)}')], b + half);
    case 250:
      return (
        [
          SolutionStep(tr('${_pc(200)} es el doble.', '${_pc(200)} is double.'), '$bs × 2 = ${mid(b * 2)}'),
          halfStep,
          SolutionStep(sum([200, 50], 250), '${fmtInt(b * 2)} + ${_f(half)} = ${fin(b * 2 + half)}'),
        ],
        b * 2 + half,
      );
  }
  if (p % 10 == 0 && p >= 20 && p <= 80) {
    final k = p ~/ 10;
    final text = switch (k) {
      2 => tr('${_pc(20)} es el doble del ${_pc(10)}.', '${_pc(20)} is double ${_pc(10)}.'),
      3 => tr('${_pc(30)} es el triple del ${_pc(10)}.', '${_pc(30)} is three times ${_pc(10)}.'),
      _ => '${_pc(p)} = $k × ${_pc(10)}.',
    };
    return ([tenStep, SolutionStep(text, '${_f(ten)} × $k = ${fin(ten * k)}')], ten * k);
  }
  if (p % 10 != 5 && p > 2 && p < 100) {
    final a = p ~/ 10;
    var d = p % 10;
    final steps = <SolutionStep>[];
    final pieces = <num>[];
    final labels = <num>[];
    if (a > 0 || d >= 5) steps.add(tenStep);
    if (a > 0) {
      final tens = ten * a;
      if (a > 1) steps.add(SolutionStep('${_pc(a * 10)} = $a × ${_pc(10)}.', '${_f(ten)} × $a = ${mid(tens)}'));
      pieces.add(tens);
      labels.add(a * 10);
    }
    if (d > 5) {
      steps.add(fiveStep);
      pieces.add(ten / 2);
      labels.add(5);
      d -= 5;
    }
    steps.add(SolutionStep(oneText, '$bs ÷ 100 = ${mid(one)}'));
    final ones = one * d;
    final single = pieces.isEmpty;
    if (d > 1) {
      steps.add(SolutionStep('${_pc(d)} = $d × ${_pc(1)}.', '${_f(one)} × $d = ${single ? fin(ones) : mid(ones)}'));
    }
    pieces.add(ones);
    labels.add(d);
    final total = pieces.fold<num>(0, (s, x) => s + x);
    if (!single) {
      steps.add(SolutionStep(sum(labels, p), '${pieces.map(_f).join(' + ')} = ${fin(total)}'));
    }
    return (steps, total);
  }
  if (p % 10 == 5 && p >= 35 && p <= 85) {
    final k = (p - 5) ~/ 10;
    final tens = ten * k;
    return (
      [
        tenStep,
        SolutionStep('${_pc(p - 5)} = $k × ${_pc(10)}.', '${_f(ten)} × $k = ${mid(tens)}'),
        fiveStep,
        SolutionStep(sum([p - 5, 5], p), '${_f(tens)} + ${_f(ten / 2)} = ${fin(tens + ten / 2)}'),
      ],
      tens + ten / 2,
    );
  }
  throw ArgumentError('Unsupported percentage $p');
}

// ─── El 10 % y sus combinaciones ────────────────────────────────────────────

Problem porcentaje(int p, int b) {
  final (steps, value) = percentRoute(p, b);
  final ans = normalize(p * b / 100);
  check(value, ans);
  return Problem(
    techniqueId: 'porcentajes',
    question: '${_pc(p)} $_of ${fmtInt(b)}',
    answer: ans,
    answerText: fmtNum(ans),
    steps: steps,
  );
}

final porcentajesRapidos = Technique(
  id: 'porcentajes',
  moduleId: 'proporciones',
  symbol: '%',
  title: const T('Porcentajes con el 10 %', 'Percentages from 10%'),
  tagline: const T('Con el 10 % y el 1 % se construye cualquier porcentaje.',
      'With 10% and 1% you can build any percentage.'),
  intro: const T(
    'El 10 % de una cantidad se obtiene dividiendo entre 10, y el 1 %, '
        'dividiendo entre 100. Con esas dos piezas se construye cualquier '
        'porcentaje: el 20 % es el doble del 10 %, el 5 % es su mitad y el 24 % es '
        'el 20 % más cuatro veces el 1 %. Es el método que enseñan la Open '
        'University y los materiales escolares británicos para calcular sin '
        'calculadora.',
    'You get 10% of an amount by dividing by 10, and 1% by dividing by 100. Any '
        'percentage can be built from those two pieces: 20% is double 10%, 5% is '
        'half of it, and 24% is 20% plus four times 1%. This is the method the Open '
        'University and British school materials teach for working without a '
        'calculator.',
  ),
  rule: const [
    T('Calcula el 10 % (divide entre 10) y, si hace falta, el 1 % (divide entre 100).',
        'Work out 10% (divide by 10) and, if needed, 1% (divide by 100).'),
    T('Obtén las piezas que necesites con dobles, mitades y múltiplos: '
        '20 % = 2 × 10 %, 5 % = la mitad del 10 %, 4 % = 4 × 1 %.',
        'Get the pieces you need with doubles, halves and multiples: '
        '20% = 2 × 10%, 5% = half of 10%, 4% = 4 × 1%.'),
    T('Suma las piezas: 24 % = 20 % + 4 %.', 'Add the pieces: 24% = 20% + 4%.'),
  ],
  examples: () => [porcentaje(15, 340), porcentaje(24, 300)],
  why: const T(
    'Calcular un porcentaje es multiplicar por una fracción de cien, y esa '
        'multiplicación se reparte sobre una suma: el 24 % de una cantidad es su '
        '20 % más su 4 %. Por eso basta con conocer unas pocas piezas fáciles y '
        'combinarlas.',
    'Taking a percentage means multiplying by a fraction of a hundred, and that '
        'multiplication distributes over a sum: 24% of an amount is 20% of it plus '
        '4% of it. That is why a few easy pieces are enough.',
  ),
  whyMath: const [
    T('24 % = 20 % + 4 %', '24% = 20% + 4%'),
    T('24 % de 300 = 60 + 12 = 72', '24% of 300 = 60 + 12 = 72'),
  ],
  tip: const T(
    'Con mitades sucesivas salen porcentajes como el 17,5 %: 10 % + 5 % + 2,5 %, '
        'donde cada pieza es la mitad de la anterior.',
    'Successive halves give percentages such as 17.5%: 10% + 5% + 2.5%, where '
        'each piece is half of the one before.',
  ),
  sources: const [
    T('Open University (OpenLearn) · porcentajes sin calculadora con el 10 % y el 1 %',
        'Open University (OpenLearn) · percentages without a calculator using 10% and 1%'),
    T('Jason Marshall · How to quickly calculate percentages (Scientific American)'),
  ],
  levels: const [
    T('10, 20, 25 y 50 %', '10, 20, 25 and 50%'),
    T('5, 15, 30 y 75 %', '5, 15, 30 and 75%'),
    T('Con piezas del 1 % (12, 17, 24 %…)', 'With 1% pieces (12, 17, 24%…)'),
  ],
  targetSeconds: const [5, 7, 9],
  generate: (Random r, int level) {
    final p = switch (level) {
      1 => pick(r, const [10, 20, 50, 25]),
      2 => pick(r, const [5, 15, 30, 75]),
      _ => pick(r, const [12, 17, 24, 18, 11, 35, 45, 65, 60, 90]),
    };
    final b = switch (p) {
      10 || 20 || 30 || 40 || 60 || 70 || 90 => 10 * rint(r, 3, 99),
      50 => 2 * rint(r, 15, 499),
      25 || 75 => 4 * rint(r, 5, 99),
      5 || 15 || 35 || 45 || 55 || 65 || 85 || 95 => 20 * rint(r, 2, 49),
      _ => 100 * rint(r, 1, 9),
    };
    return porcentaje(p, b);
  },
);

// ─── Darle la vuelta ────────────────────────────────────────────────────────

/// [x] % of [y], solved as [y] % of [x].
Problem porcentajeVuelta(int x, int y) {
  final (steps, value) = percentRoute(y, x);
  final ans = normalize(x * y / 100);
  check(value, ans);
  return Problem(
    techniqueId: 'pct_vuelta',
    question: '${_pc(x)} $_of $y',
    answer: ans,
    answerText: fmtNum(ans),
    steps: [
      SolutionStep(
        tr('Dale la vuelta: es más cómodo calcular el ${_pc(y)} de $x.',
            'Swap them: ${_pc(y)} of $x is easier to work out.'),
        '${_pc(x)} $_of $y = {${_pc(y)} $_of $x}',
      ),
      ...steps,
    ],
  );
}

final darLaVuelta = Technique(
  id: 'pct_vuelta',
  moduleId: 'proporciones',
  symbol: '↻%',
  title: const T('Dar la vuelta al porcentaje', 'Flipping the percentage'),
  tagline: const T('El 16 % de 25 es lo mismo que el 25 % de 16.', '16% of 25 is the same as 25% of 16.'),
  intro: const T(
    'Un porcentaje es una multiplicación disfrazada, y en una multiplicación el '
        'orden no importa. Por eso el 16 % de 25 coincide con el 25 % de 16, que es '
        '4. Cuando uno de los dos números es amigable (25, 50, 20 o 150), conviene '
        'darle la vuelta. El truco, que Brain Station incluye en su serie de cálculo '
        'mental, se hizo viral en redes en 2019.',
    'A percentage is a multiplication in disguise, and in a multiplication the '
        'order does not matter. So 16% of 25 equals 25% of 16, which is 4. When one '
        'of the two numbers is friendly (25, 50, 20 or 150), it pays to swap them. '
        'Brain Station includes the trick in its mental math series, and it went '
        'viral on social media in 2019.',
  ),
  rule: const [
    T('Fíjate en cuál de los dos números es más cómodo como porcentaje.',
        'Look at which of the two numbers is easier to use as a percentage.'),
    T('Intercambia los papeles: el x % de y pasa a ser el y % de x.',
        'Swap their roles: x% of y becomes y% of x.'),
    T('Calcula ese porcentaje cómodo: el 25 % es un cuarto; el 50 %, la mitad; el '
        '150 %, el número más su mitad.',
        'Work out that easy percentage: 25% is a quarter, 50% is half, and 150% is '
        'the number plus half of it.'),
  ],
  examples: () => [porcentajeVuelta(16, 25), porcentajeVuelta(12, 250)],
  why: const T(
    'El x % de y vale x · y ÷ 100, y el y % de x vale y · x ÷ 100. Son el mismo '
        'producto escrito en otro orden.',
    'x% of y is x · y ÷ 100, and y% of x is y · x ÷ 100. They are the same product '
        'written in a different order.',
  ),
  whyMath: const [
    T('16 % de 25 = 16 · 25 ÷ 100', '16% of 25 = 16 · 25 ÷ 100'),
    T('= 25 % de 16 = 4', '= 25% of 16 = 4'),
  ],
  tip: const T(
    'Funciona también por encima del 100 %: el 8 % de 150 es el 150 % de 8, es '
        'decir, 8 + 4 = 12.',
    'It also works above 100%: 8% of 150 is 150% of 8, that is, 8 + 4 = 12.',
  ),
  sources: const [
    T('Brain Station · How to Calculate Faster than a Calculator #2'),
    T('ScienceAlert · el truco viral «x % de y = y % de x»', 'ScienceAlert · the viral "x% of y = y% of x" trick'),
  ],
  levels: const [
    T('Con 50 y 25', 'With 50 and 25'),
    T('Con 20, 40 y 75', 'With 20, 40 and 75'),
    T('Con 125, 150 y 250', 'With 125, 150 and 250'),
  ],
  targetSeconds: const [5, 6, 8],
  generate: (Random r, int level) {
    const trivial = {10, 20, 25, 40, 50, 75, 100};
    final y = switch (level) {
      1 => pick(r, const [50, 25]),
      2 => pick(r, const [20, 40, 75]),
      _ => pick(r, const [125, 150, 250]),
    };
    int x;
    do {
      x = switch (y) {
        50 || 150 || 250 => 2 * rint(r, 3, 24),
        25 || 75 || 125 => 4 * rint(r, 2, 12),
        _ => 5 * rint(r, 3, 19),
      };
    } while (trivial.contains(x) || x == y);
    return porcentajeVuelta(x, y);
  },
);

// ─── Fracciones y porcentajes ───────────────────────────────────────────────

String get _toHundred => tr('Lleva el denominador a 100: multiplica arriba y abajo por',
    'Bring the denominator to 100: multiply top and bottom by');

Problem fraccionAPorcentaje(int a, int b) {
  final pct = normalize(a * 100 / b);
  final List<SolutionStep> steps;
  if (100 % b == 0) {
    final k = 100 ~/ b;
    steps = [
      SolutionStep('$_toHundred $k.', '$a/$b = {${a * k}/100}'),
      SolutionStep(tr('Sobre 100, el numerador es el porcentaje.', 'Over 100, the numerator is the percentage.'),
          '${a * k}/100 = <${_pc(a * k)}>'),
    ];
    check(a * k, pct);
  } else {
    final unit = 100 / b;
    steps = a == 1
        ? [
            SolutionStep(tr('Es una fracción unidad: conviene saberla de memoria.',
                'It is a unit fraction, worth knowing by heart.'), '1/$b = <${_pc(unit)}>'),
          ]
        : [
            SolutionStep(tr('Parte de la fracción unidad.', 'Start from the unit fraction.'), '1/$b = {${_pc(unit)}}'),
            SolutionStep(tr('Multiplica por $a.', 'Multiply by $a.'), '$a × ${_pc(unit)} = <${_pc(a * unit)}>'),
          ];
    check(a * unit, pct);
  }
  return Problem(
    techniqueId: 'fracciones',
    question: '$a/$b',
    prompt: tr('Exprésalo en porcentaje.', 'Write it as a percentage.'),
    answer: pct,
    answerText: _pc(pct),
    suffix: '%',
    decimalInput: true,
    steps: steps,
  );
}

/// [p] % of [n], computed as the fraction [a]/[b] of [n].
Problem porcentajeComoFraccion(num p, int a, int b, int n) {
  final part = n ~/ b;
  final ans = a * part;
  check(ans, p * n / 100);
  return Problem(
    techniqueId: 'fracciones',
    question: '${_pc(p)} $_of ${fmtInt(n)}',
    answer: ans,
    answerText: fmtInt(ans),
    steps: [
      SolutionStep(tr('${_pc(p)} es la fracción $a/$b.', '${_pc(p)} is the fraction $a/$b.'), '${_pc(p)} = {$a/$b}'),
      if (a == 1)
        SolutionStep(tr('Divide entre $b.', 'Divide by $b.'), '${fmtInt(n)} ÷ $b = <${fmtInt(ans)}>')
      else ...[
        SolutionStep(tr('Calcula 1/$b de ${fmtInt(n)}.', 'Work out 1/$b of ${fmtInt(n)}.'),
            '${fmtInt(n)} ÷ $b = {${fmtInt(part)}}'),
        SolutionStep(tr('Multiplica por $a.', 'Multiply by $a.'), '${fmtInt(part)} × $a = <${fmtInt(ans)}>'),
      ],
    ],
  );
}

const _fractionTable = <(num, int, int)>[
  (12.5, 1, 8),
  (37.5, 3, 8),
  (62.5, 5, 8),
  (87.5, 7, 8),
  (75, 3, 4),
  (20, 1, 5),
  (40, 2, 5),
  (60, 3, 5),
  (80, 4, 5),
];

(int, int) _coprimeFraction(Random r, List<int> denominators) {
  while (true) {
    final b = pick(r, denominators);
    final a = rint(r, 1, b - 1);
    if (a.gcd(b) == 1) return (a, b);
  }
}

final fraccionesPorcentajes = Technique(
  id: 'fracciones',
  moduleId: 'proporciones',
  symbol: '½',
  title: const T('Fracciones y porcentajes', 'Fractions and percentages'),
  tagline: const T('Medios, cuartos, quintos y octavos en porcentaje.',
      'Halves, quarters, fifths and eighths as percentages.'),
  intro: const T(
    'Algunas fracciones aparecen tanto que conviene saberlas de memoria como '
        'porcentajes, como recomienda la Open University: 1/2 es el 50 %, 1/4 el '
        '25 %, 3/4 el 75 %, 1/5 el 20 % y 1/10 el 10 %. Con los octavos (1/8 = '
        '12,5 %), porcentajes como el 37,5 % o el 62,5 % pasan a ser fracciones '
        'sencillas: el 62,5 % de 48 son cinco octavos de 48.',
    'Some fractions come up so often that it is worth knowing them by heart as '
        'percentages, as the Open University recommends: 1/2 is 50%, 1/4 is 25%, '
        '3/4 is 75%, 1/5 is 20% and 1/10 is 10%. With eighths (1/8 = 12.5%), '
        'percentages like 37.5% or 62.5% become simple fractions: 62.5% of 48 is '
        'five eighths of 48.',
  ),
  rule: const [
    T('Si el denominador cabe en 100, multiplica arriba y abajo hasta tener 100: '
        '3/4 = 75/100 = 75 %.',
        'If the denominator divides 100, multiply top and bottom until you get 100: '
        '3/4 = 75/100 = 75%.'),
    T('Si no cabe, parte de la fracción unidad: 1/8 = 12,5 %, así que 3/8 = 37,5 %.',
        "If it doesn't, start from the unit fraction: 1/8 = 12.5%, so 3/8 = 37.5%."),
    T('Para un porcentaje poco habitual, usa su fracción: el 62,5 % de 48 son 5/8 de 48.',
        'For an unusual percentage, use its fraction: 62.5% of 48 is 5/8 of 48.'),
  ],
  examples: () => [fraccionAPorcentaje(3, 8), porcentajeComoFraccion(62.5, 5, 8, 48)],
  why: const T(
    'Un porcentaje es una razón con denominador 100: 25 % = 25/100 = 1/4. '
        'Cambiar de forma no altera el valor, y elegir la más cómoda es la mitad '
        'del cálculo.',
    'A percentage is a ratio with denominator 100: 25% = 25/100 = 1/4. Changing '
        'the form does not change the value, and choosing the convenient form is '
        'half the calculation.',
  ),
  whyMath: const [
    T('1/8 = 12,5/100 = 12,5 %', '1/8 = 12.5/100 = 12.5%'),
    T('62,5 % = 5 × 12,5 % = 5/8', '62.5% = 5 × 12.5% = 5/8'),
  ],
  tip: const T(
    'Las equivalencias más útiles: 1/2 = 50 %, 1/4 = 25 %, 3/4 = 75 %, '
        '1/5 = 20 %, 1/8 = 12,5 %, 1/10 = 10 %, 1/20 = 5 % y 1/25 = 4 %.',
    'The most useful equivalences: 1/2 = 50%, 1/4 = 25%, 3/4 = 75%, 1/5 = 20%, '
        '1/8 = 12.5%, 1/10 = 10%, 1/20 = 5% and 1/25 = 4%.',
  ),
  sources: const [
    T('Open University (OpenLearn) · equivalencias entre fracciones, decimales y porcentajes',
        'Open University (OpenLearn) · equivalences between fractions, decimals and percentages'),
    T('OpenStax · Prealgebra, 6.1 Understand Percent'),
  ],
  levels: const [
    T('Medios, cuartos, quintos y décimos', 'Halves, quarters, fifths and tenths'),
    T('Octavos, veinteavos y otros', 'Eighths, twentieths and others'),
    T('Porcentajes como fracciones', 'Percentages as fractions'),
  ],
  targetSeconds: const [4, 6, 8],
  generate: (Random r, int level) {
    switch (level) {
      case 1:
        final (a, b) = _coprimeFraction(r, const [2, 4, 5, 10]);
        return fraccionAPorcentaje(a, b);
      case 2:
        final (a, b) = _coprimeFraction(r, const [8, 8, 20, 25, 40]);
        return fraccionAPorcentaje(a, b);
      default:
        final (p, a, b) = pick(r, _fractionTable);
        return porcentajeComoFraccion(p, a, b, b * rint(r, 3, 15));
    }
  },
);

// ─── ¿Qué porcentaje es? ────────────────────────────────────────────────────

Problem quePorcentaje(int part, int total, {bool decimal = false}) {
  final pct = normalize(part * 100 / total);
  final steps = <SolutionStep>[
    SolutionStep(tr('Escribe la fracción: la parte arriba y el total abajo.',
        'Write the fraction: the part on top, the total below.'), '$part/$total'),
  ];
  var a = part, b = total;
  if (100 % total != 0) {
    final g = part.gcd(total);
    if (g > 1) {
      a = part ~/ g;
      b = total ~/ g;
      steps.add(SolutionStep(tr('Simplifica: divide arriba y abajo entre $g.', 'Simplify: divide top and bottom by $g.'),
          '$part/$total = {$a/$b}'));
    }
  }
  if (100 % b == 0) {
    final k = 100 ~/ b;
    steps.add(SolutionStep('$_toHundred $k.', '$a/$b = {${a * k}/100} = <${_pc(a * k)}>'));
    check(a * k, pct);
  } else {
    final unit = 100 / b;
    steps.add(SolutionStep(
      tr('Usa la fracción unidad: 1/$b = ${_pc(unit)}.', 'Use the unit fraction: 1/$b = ${_pc(unit)}.'),
      '$a × ${_pc(unit)} = <${_pc(a * unit)}>',
    ));
    check(a * unit, pct);
  }
  return Problem(
    techniqueId: 'que_porcentaje',
    question: '$part $_of $total',
    prompt: tr('¿Qué porcentaje es?', 'What percentage is it?'),
    answer: pct,
    answerText: _pc(pct),
    suffix: '%',
    decimalInput: decimal,
    steps: steps,
  );
}

final quePorcentajeEs = Technique(
  id: 'que_porcentaje',
  moduleId: 'proporciones',
  symbol: '?%',
  title: const T('¿Qué porcentaje es?', 'What percentage is it?'),
  tagline: const T('Escribe la fracción y llévala a cien.', 'Write the fraction and scale it to 100.'),
  intro: const T(
    'Un porcentaje es una razón cuyo denominador es 100, como lo definen los '
        'libros de texto abiertos de OpenStax. Para saber qué porcentaje es 18 de '
        '72 basta con escribir la fracción 18/72 y transformarla hasta que tenga '
        '100 abajo. A veces es inmediato (7 de 20 son '
        '35 de 100) y otras conviene simplificar antes (18/72 = 1/4 = 25 %).',
    'A percentage is a ratio whose denominator is 100, as the OpenStax open '
        'textbooks define it. To find what percentage 18 is of 72, write the '
        'fraction 18/72 and transform it until it has 100 at the bottom. Sometimes '
        'that is immediate (7 out of 20 is 35 out of 100), and sometimes it helps '
        'to simplify first (18/72 = 1/4 = 25%).',
  ),
  rule: const [
    T('Escribe la fracción: la parte arriba y el total abajo.', 'Write the fraction: the part on top, the total below.'),
    T('Simplifica si el total no cabe en 100: 18/72 = 1/4.', "Simplify if the total doesn't divide 100: 18/72 = 1/4."),
    T('Multiplica arriba y abajo hasta tener 100 en el denominador.',
        'Multiply top and bottom until the denominator is 100.'),
  ],
  examples: () => [quePorcentaje(7, 20), quePorcentaje(18, 72)],
  why: const T(
    'Un porcentaje es una fracción con denominador 100. Multiplicar o dividir '
        'arriba y abajo por el mismo número no cambia su valor, solo su aspecto.',
    'A percentage is a fraction with denominator 100. Multiplying or dividing top '
        'and bottom by the same number changes how it looks, not its value.',
  ),
  whyMath: const [
    T('7/20 = 35/100 = 35 %', '7/20 = 35/100 = 35%'),
    T('18/72 = 1/4 = 25/100 = 25 %', '18/72 = 1/4 = 25/100 = 25%'),
  ],
  tip: const T(
    'Sirve para notas y estadísticas: 27 aciertos de 30 son 9/10, es decir, un 90 %.',
    'It works for grades and statistics: 27 correct answers out of 30 is 9/10, that is, 90%.',
  ),
  sources: const [
    T('OpenStax · Prealgebra, 6.1 Understand Percent (un porcentaje es una razón con denominador 100)',
        'OpenStax · Prealgebra, 6.1 Understand Percent (a percent is a ratio whose denominator is 100)'),
    T('Open University (OpenLearn) · equivalencias entre fracciones, decimales y porcentajes',
        'Open University (OpenLearn) · equivalences between fractions, decimals and percentages'),
  ],
  levels: const [
    T('Totales de 10, 20, 25 y 50', 'Totals of 10, 20, 25 and 50'),
    T('Simplificando primero', 'Simplifying first'),
    T('Octavos y cuarentavos', 'Eighths and fortieths'),
  ],
  targetSeconds: const [5, 7, 8],
  generate: (Random r, int level) {
    switch (level) {
      case 1:
        final total = pick(r, const [10, 20, 25, 50]);
        return quePorcentaje(rint(r, 1, total - 1), total);
      case 2:
        while (true) {
          final (a, b) = _coprimeFraction(r, const [2, 4, 5, 10, 20, 25]);
          final k = rint(r, 2, 12);
          if (100 % (b * k) != 0 && b * k <= 150) return quePorcentaje(a * k, b * k);
        }
      default:
        final (a, b) = _coprimeFraction(r, const [8, 8, 40]);
        final k = rint(r, 1, b == 8 ? 6 : 3);
        return quePorcentaje(a * k, b * k, decimal: true);
    }
  },
);

// ─── Descuentos, IVA y propinas ─────────────────────────────────────────────

String _vatPrompt(int p) => tr('Precio con IVA del ${_pc(p)}', 'Price with ${_pc(p)} VAT');
String _tipPrompt(int p) => tr('Cuenta con propina del ${_pc(p)}', 'Bill with a ${_pc(p)} tip');

Problem descuento(int price, int p) {
  final (steps, amount) = percentRoute(p, price, closing: false);
  final total = price - amount;
  check(total, price * (100 - p) / 100);
  final multiplier = _f((100 - p) / 100);
  return Problem(
    techniqueId: 'descuentos',
    question: '${_eur(price)} − ${_pc(p)}',
    prompt: tr('Precio con un ${_pc(p)} de descuento', 'Price with a ${_pc(p)} discount'),
    answer: normalize(total.toDouble()),
    answerText: _eur(total),
    suffix: '€',
    steps: [
      ...steps,
      SolutionStep(tr('Réstalo del precio.', 'Subtract it from the price.'),
          '${fmtInt(price)} − ${_f(amount)} = <${_eur(total)}>'),
      SolutionStep(
        tr('Otra forma: con un ${_pc(p)} de descuento pagas el ${_pc(100 - p)}, así que multiplicas por $multiplier.',
            'Another way: with a ${_pc(p)} discount you pay ${_pc(100 - p)}, so multiply by $multiplier.'),
        '${fmtInt(price)} × $multiplier = <${_eur(total)}>',
      ),
    ],
  );
}

Problem aumento(int price, int p, String prompt) {
  final (steps, amount) = percentRoute(p, price, closing: false);
  final total = price + amount;
  check(total, price * (100 + p) / 100);
  final multiplier = _f((100 + p) / 100);
  return Problem(
    techniqueId: 'descuentos',
    question: '${_eur(price)} + ${_pc(p)}',
    prompt: prompt,
    answer: normalize(total.toDouble()),
    answerText: _eur(total),
    suffix: '€',
    steps: [
      ...steps,
      SolutionStep(tr('Súmalo al precio.', 'Add it to the price.'), '${fmtInt(price)} + ${_f(amount)} = <${_eur(total)}>'),
      SolutionStep(
        tr('Otra forma: pagas el ${_pc(100 + p)}, así que multiplicas por $multiplier.',
            'Another way: you pay ${_pc(100 + p)}, so multiply by $multiplier.'),
        '${fmtInt(price)} × $multiplier = <${_eur(total)}>',
      ),
    ],
  );
}

final descuentosIva = Technique(
  id: 'descuentos',
  moduleId: 'proporciones',
  symbol: '−%',
  title: const T('Descuentos, IVA y propinas', 'Discounts, VAT and tips'),
  tagline: const T('Calcula la parte y réstala o súmala.', 'Work out the part, then subtract or add it.'),
  intro: const T(
    'Un descuento del 20 % significa pagar el 80 % del precio, y un IVA del '
        '21 %, pagar el 121 %. Hay dos caminos: calcular la parte con las piezas del '
        '10 % y el 1 % y restarla o sumarla, o multiplicar directamente por lo que '
        'se paga (× 0,8 o × 1,21). De cabeza suele ser más cómodo el primero; el '
        'segundo es el que usan bancos y asesorías para el IVA.',
    'A 20% discount means paying 80% of the price, and 21% VAT means paying 121%. '
        'There are two routes: work out the part with the 10% and 1% pieces and '
        'subtract or add it, or multiply directly by what you pay (× 0.8 or × 1.21). '
        'In your head the first is usually easier; the second is the one banks and '
        'accountants use for VAT.',
  ),
  rule: const [
    T('Calcula la parte con las piezas del 10 % y el 1 %: para el IVA general, 21 % = 20 % + 1 %.',
        'Work out the part with the 10% and 1% pieces: for the standard Spanish VAT rate, 21% = 20% + 1%.'),
    T('Si es un descuento, réstala del precio; si es un aumento, súmala.',
        'For a discount, subtract it from the price; for an increase, add it.'),
    T('Para comprobar, multiplica por lo que pagas: con un 15 % de descuento, por 0,85; con IVA, por 1,21.',
        'To check, multiply by what you pay: with a 15% discount, by 0.85; with VAT, by 1.21.'),
  ],
  examples: () => [descuento(80, 15), aumento(200, 21, _vatPrompt(21))],
  why: const T(
    'Quitar el 20 % de un precio es lo mismo que quedarse con el 80 %: '
        'P − 0,2 · P = 0,8 · P. Por eso un descuento del 25 % deja tres cuartas '
        'partes del precio.',
    'Taking 20% off a price is the same as keeping 80% of it: P − 0.2 · P = 0.8 · P. '
        'That is why a 25% discount leaves three quarters of the price.',
  ),
  whyMath: const [
    T('80 − 20 % de 80 = 80 − 16 = 64', '80 − 20% of 80 = 80 − 16 = 64'),
    T('= 0,8 · 80', '= 0.8 · 80'),
  ],
  tip: const T(
    'Dos descuentos seguidos no se suman: un 20 % y luego un 10 % equivalen a un '
        '28 %, porque el segundo se aplica sobre un precio ya rebajado.',
    "Two discounts in a row don't simply add up: 20% followed by 10% comes to 28%, "
        'because the second one applies to a price that is already reduced.',
  ),
  sources: const [
    T('Open University (OpenLearn) · piezas del 10 % y el 1 %', 'Open University (OpenLearn) · building from 10% and 1%'),
    T('Maths at Home · multiplicadores decimales (100 % − 15 % = 85 % → × 0,85)',
        'Maths at Home · decimal multipliers (100% − 15% = 85% → × 0.85)'),
    T('Agencia Tributaria · tipos de IVA (21 % general, 10 % reducido)',
        'Agencia Tributaria (Spain) · VAT rates (21% standard, 10% reduced)'),
    T('Banco Santander · sumar el IVA multiplicando por 1,21', 'Banco Santander · adding VAT by multiplying by 1.21'),
  ],
  levels: const [
    T('Descuentos redondos', 'Round discounts'),
    T('IVA y propinas', 'VAT and tips'),
    T('Descuentos de 15, 30, 35 y 45 %', 'Discounts of 15, 30, 35 and 45%'),
  ],
  targetSeconds: const [6, 8, 9],
  generate: (Random r, int level) {
    switch (level) {
      case 1:
        return descuento(20 * rint(r, 2, 25), pick(r, const [10, 20, 25, 50]));
      case 2:
        return switch (pick(r, const [21, 21, 10, 15])) {
          21 => aumento(100 * rint(r, 1, 9), 21, _vatPrompt(21)),
          10 => aumento(
              10 * rint(r, 3, 60),
              10,
              chance(r, 0.5)
                  ? _tipPrompt(10)
                  : tr('Precio con IVA reducido del ${_pc(10)}', 'Price with the reduced ${_pc(10)} VAT rate'),
            ),
          _ => aumento(20 * rint(r, 2, 15), 15, _tipPrompt(15)),
        };
      default:
        return descuento(20 * rint(r, 2, 25), pick(r, const [15, 30, 35, 45, 40, 60]));
    }
  },
);

// ─── El precio antes del descuento ──────────────────────────────────────────

Problem precioOriginal(int original, int d) {
  final rest = 100 - d;
  final paid = original * rest ~/ 100;
  check(paid * 100 / rest, original);
  final otherWay = tr('Otra forma: divide entre el multiplicador.', 'Another way: divide by the multiplier.');
  final List<SolutionStep> steps;
  if (d == 50) {
    steps = [
      SolutionStep(tr('Pagas el ${_pc(50)}, la mitad: el precio era el doble.',
          'You pay ${_pc(50)}, half: the price was double.'), '${fmtInt(paid)} × 2 = <${_eur(original)}>'),
    ];
  } else if (d == 25) {
    final quarter = paid ~/ 3;
    steps = [
      SolutionStep(tr('Pagas el ${_pc(75)} del precio: tres cuartos.', 'You pay ${_pc(75)} of the price: three quarters.'),
          '${_pc(75)} [→] ${_eur(paid)}'),
      SolutionStep(tr('Un cuarto es la tercera parte de lo que pagas.', 'One quarter is a third of what you pay.'),
          '${fmtInt(paid)} ÷ 3 = {${fmtInt(quarter)}}'),
      SolutionStep(tr('El precio completo son cuatro cuartos.', 'The full price is four quarters.'),
          '${fmtInt(quarter)} × 4 = <${_eur(original)}>'),
      SolutionStep(otherWay, '${fmtInt(paid)} ÷ ${_f(0.75)} = <${_eur(original)}>'),
    ];
  } else {
    final parts = rest ~/ 10;
    final ten = paid ~/ parts;
    steps = [
      SolutionStep(tr('Lo que pagas es el ${_pc(rest)} del precio.', 'What you pay is ${_pc(rest)} of the price.'),
          '${_pc(rest)} [→] ${_eur(paid)}'),
      SolutionStep(tr('Divide entre $parts para obtener el ${_pc(10)}.', 'Divide by $parts to get ${_pc(10)}.'),
          '${fmtInt(paid)} ÷ $parts = {${fmtInt(ten)}}'),
      SolutionStep(tr('Multiplica por 10 para llegar al ${_pc(100)}.', 'Multiply by 10 to reach ${_pc(100)}.'),
          '${fmtInt(ten)} × 10 = <${_eur(original)}>'),
      SolutionStep(otherWay, '${fmtInt(paid)} ÷ ${_f(rest / 100)} = <${_eur(original)}>'),
    ];
  }
  return Problem(
    techniqueId: 'precio_original',
    question: '{?} − ${_pc(d)} = ${_eur(paid)}',
    prompt: tr('Con un ${_pc(d)} de descuento pagas ${_eur(paid)}. ¿Cuánto costaba?',
        'With a ${_pc(d)} discount you pay ${_eur(paid)}. What was the original price?'),
    answer: original,
    answerText: _eur(original),
    suffix: '€',
    steps: steps,
  );
}

Problem precioSinIva(int base, int iva) {
  assert(iva == 21 || iva == 10);
  final total = base * (100 + iva) ~/ 100;
  check(total * 100 / (100 + iva), base);
  final List<SolutionStep> steps;
  if (iva == 21) {
    final one = base ~/ 100;
    steps = [
      SolutionStep(tr('Con IVA pagas el ${_pc(121)} del precio.', 'With VAT you pay ${_pc(121)} of the price.'),
          '${_pc(121)} [→] ${_eur(total)}'),
      SolutionStep(tr('Divide entre 121 para obtener el ${_pc(1)}.', 'Divide by 121 to get ${_pc(1)}.'),
          '${fmtInt(total)} ÷ 121 = {${fmtInt(one)}}'),
      SolutionStep(tr('Multiplica por 100.', 'Multiply by 100.'), '${fmtInt(one)} × 100 = <${_eur(base)}>'),
      SolutionStep(tr('Otra forma: divide entre ${_f(1.21)}.', 'Another way: divide by ${_f(1.21)}.'),
          '${fmtInt(total)} ÷ ${_f(1.21)} = <${_eur(base)}>'),
    ];
  } else {
    final ten = base ~/ 10;
    steps = [
      SolutionStep(tr('Con IVA pagas el ${_pc(110)} del precio: once veces el ${_pc(10)}.',
          'With VAT you pay ${_pc(110)} of the price: eleven times ${_pc(10)}.'), '${_pc(110)} [→] ${_eur(total)}'),
      SolutionStep(tr('Divide entre 11 para obtener el ${_pc(10)}.', 'Divide by 11 to get ${_pc(10)}.'),
          '${fmtInt(total)} ÷ 11 = {${fmtInt(ten)}}'),
      SolutionStep(tr('Multiplica por 10.', 'Multiply by 10.'), '${fmtInt(ten)} × 10 = <${_eur(base)}>'),
      SolutionStep(tr('Otra forma: divide entre ${_f(1.1)}.', 'Another way: divide by ${_f(1.1)}.'),
          '${fmtInt(total)} ÷ ${_f(1.1)} = <${_eur(base)}>'),
    ];
  }
  return Problem(
    techniqueId: 'precio_original',
    question: '{?} + ${_pc(iva)} = ${_eur(total)}',
    prompt: tr('Con IVA del ${_pc(iva)} pagas ${_eur(total)}. ¿Cuál es el precio sin IVA?',
        'With ${_pc(iva)} VAT you pay ${_eur(total)}. What is the price before VAT?'),
    answer: base,
    answerText: _eur(base),
    suffix: '€',
    steps: steps,
  );
}

final precioOriginalTecnica = Technique(
  id: 'precio_original',
  moduleId: 'proporciones',
  symbol: '←%',
  title: const T('Precio original', 'Original price'),
  tagline: const T('Cuánto costaba algo antes de la rebaja o sin IVA.',
      'What something cost before the discount or without VAT.'),
  intro: const T(
    'Si con un 20 % de descuento pagas 48 €, esos 48 € son el 80 % del precio '
        'original. El error habitual es sumar el 20 % de 48. Lo correcto es el '
        'método unitario: averiguar cuánto vale una parte, aquí el 10 % '
        '(48 ÷ 8 = 6), y llegar al 100 % (60 €). También se puede dividir entre el '
        'multiplicador: 48 ÷ 0,8 = 60. Para quitar el IVA se divide entre 1,21.',
    'If you pay €48 after a 20% discount, that €48 is 80% of the original price. '
        'The usual mistake is to add 20% of 48. The correct approach is the unitary '
        'method: find what one part is worth, here 10% (48 ÷ 8 = 6), and scale up '
        'to 100% (€60). You can also divide by the multiplier: 48 ÷ 0.8 = 60. To '
        'remove VAT, divide by 1.21.',
  ),
  rule: const [
    T('Averigua qué porcentaje del precio representa lo que pagas: con un 20 % de descuento, el 80 %.',
        'Work out what percentage of the price you are paying: with a 20% discount, 80%.'),
    T('Divide para obtener una parte: 48 ÷ 8 = 6 es el 10 %.', 'Divide to get one part: 48 ÷ 8 = 6 is 10%.'),
    T('Multiplica hasta llegar al 100 %: 6 × 10 = 60. O divide directamente entre '
        'el multiplicador: 48 ÷ 0,8 = 60.',
        'Multiply up to 100%: 6 × 10 = 60. Or divide directly by the multiplier: '
        '48 ÷ 0.8 = 60.'),
  ],
  examples: () => [precioOriginal(60, 20), precioSinIva(200, 21)],
  why: const T(
    'Si P es el precio original, pagar 48 € con un 20 % de descuento significa '
        'que 0,8 · P = 48. Al despejar, P = 48 ÷ 0,8 = 60.',
    'If P is the original price, paying €48 with a 20% discount means '
        '0.8 · P = 48. Solving for P gives P = 48 ÷ 0.8 = 60.',
  ),
  whyMath: const [T('0,8 · P = 48', '0.8 · P = 48'), T('P = 48 ÷ 0,8 = 60', 'P = 48 ÷ 0.8 = 60')],
  tip: const T('Comprueba siempre en sentido contrario: el 20 % de 60 es 12, y 60 − 12 = 48.',
      'Always check in the other direction: 20% of 60 is 12, and 60 − 12 = 48.'),
  sources: const [
    T('Maths at Home · porcentajes inversos: método unitario y multiplicador',
        'Maths at Home · reverse percentages: unitary method and multiplier'),
    T('Banco Santander · quitar el IVA dividiendo entre 1,21 (121 ÷ 1,21 = 100)',
        'Banco Santander · removing VAT by dividing by 1.21 (121 ÷ 1.21 = 100)'),
  ],
  levels: const [
    T('Descuentos del 50, 25 y 20 %', '50, 25 and 20% off'),
    T('Precio sin IVA', 'Price before VAT'),
    T('Descuentos del 10, 30, 40 y 60 %', '10, 30, 40 and 60% off'),
  ],
  targetSeconds: const [7, 9, 10],
  generate: (Random r, int level) {
    switch (level) {
      case 1:
        return precioOriginal(20 * rint(r, 2, 25), pick(r, const [50, 25, 20]));
      case 2:
        return pick(r, const [21, 10]) == 21
            ? precioSinIva(100 * rint(r, 1, 9), 21)
            : precioSinIva(10 * rint(r, 3, 50), 10);
      default:
        return precioOriginal(10 * rint(r, 3, 60), pick(r, const [10, 30, 40, 60]));
    }
  },
);

// ─── Regla de tres ──────────────────────────────────────────────────────────

const _items = [
  T('cuadernos', 'notebooks'),
  T('cafés', 'coffees'),
  T('entradas de cine', 'movie tickets'),
  T('billetes de metro', 'metro tickets'),
  T('kg de naranjas', 'kg of oranges'),
  T('barras de pan', 'loaves of bread'),
];
const _ingredients = [
  T('arroz', 'rice'),
  T('harina', 'flour'),
  T('pasta'),
  T('azúcar', 'sugar'),
];

Problem reglaTres(int n1, num v1, int n2, String item, {bool decimal = false}) {
  final per = v1 / n1;
  final v2 = normalize(per * n2);
  check(v2, v1 * n2 / n1);
  final classic = tr('Otra forma, la regla de tres clásica: multiplica en cruz y divide.',
      'Another way, the classic rule of three: cross-multiply and divide.');
  return Problem(
    techniqueId: 'regla_tres',
    question: '$n1 [→] ${_money(v1)}      $n2 [→] {?}',
    prompt: tr('$n1 $item cuestan ${_money(v1)}. ¿Y $n2?', '$n1 $item cost ${_money(v1)}. How much for $n2?'),
    answer: v2,
    answerText: _money(v2),
    suffix: '€',
    decimalInput: decimal,
    steps: [
      SolutionStep(tr('Reduce a la unidad: ¿cuánto vale uno?', 'Reduce to one unit: how much is one?'),
          '${_money(v1)} ÷ $n1 = {${_money(per)}}'),
      SolutionStep(tr('Multiplica por $n2.', 'Multiply by $n2.'), '${_money(per)} × $n2 = <${_money(v2)}>'),
      SolutionStep(classic, '${_money(v1)} × $n2 ÷ $n1 = <${_money(v2)}>'),
    ],
  );
}

Problem reglaTresFactor(int n1, int v1, int n2, String ingredient) {
  final factor = n2 / n1;
  final v2 = normalize(v1 * factor);
  check(v2, v1 * n2 / n1);
  String g(num v) => '${_f(v)}${kNbsp}g';
  final apply = switch (factor) {
    1.5 => SolutionStep(tr('Multiplicar por ${_f(1.5)} es sumar la mitad.', 'Multiplying by ${_f(1.5)} means adding half.'),
        '${fmtInt(v1)} + ${fmtInt(v1 ~/ 2)} = <${g(v2)}>'),
    2.5 => SolutionStep(tr('Por ${_f(2.5)}: el doble más la mitad.', 'Times ${_f(2.5)}: double plus half.'),
        '${fmtInt(v1 * 2)} + ${fmtInt(v1 ~/ 2)} = <${g(v2)}>'),
    0.5 => SolutionStep(tr('La mitad de personas, la mitad de cantidad.', 'Half the people, half the amount.'),
        '${fmtInt(v1)} ÷ 2 = <${g(v2)}>'),
    _ => SolutionStep(tr('Aplica el mismo factor.', 'Apply the same factor.'), '${fmtInt(v1)} × ${_f(factor)} = <${g(v2)}>'),
  };
  return Problem(
    techniqueId: 'regla_tres',
    question: '$n1 [→] ${g(v1)}      $n2 [→] {?}',
    prompt: tr('Para $n1 personas se usan ${g(v1)} de $ingredient. ¿Y para $n2?',
        'A recipe for $n1 people uses ${g(v1)} of $ingredient. How much for $n2?'),
    answer: v2,
    answerText: g(v2),
    suffix: 'g',
    steps: [
      SolutionStep(tr('Compara las cantidades: de $n1 a $n2 personas.', 'Compare the amounts: from $n1 to $n2 people.'),
          '$n2 ÷ $n1 = {${_f(factor)}}'),
      apply,
      SolutionStep(
        tr('Otra forma, la regla de tres clásica: multiplica en cruz y divide.',
            'Another way, the classic rule of three: cross-multiply and divide.'),
        '${fmtInt(v1)} × $n2 ÷ $n1 = <${g(v2)}>',
      ),
    ],
  );
}

const _factorPairs = [(2, 3), (4, 6), (6, 9), (8, 12), (2, 5), (4, 10), (8, 4), (6, 3), (10, 5)];

final reglaDeTres = Technique(
  id: 'regla_tres',
  moduleId: 'proporciones',
  symbol: 'a∶b',
  title: const T('Regla de tres', 'Rule of three'),
  tagline: const T('Reduce a la unidad o busca el factor.', 'Reduce to one unit or find the factor.'),
  intro: const T(
    'Si 4 cuadernos cuestan 12 €, 7 cuadernos cuestan 21 €: primero se averigua '
        'cuánto vale uno (3 €) y después se multiplica. Es la reducción a la '
        'unidad, la forma más transparente de resolver una regla de tres directa. '
        'Cuando las cantidades guardan una relación sencilla, como de 6 a 9 '
        'personas, es más rápido aplicar el factor constante (× 1,5). Son las dos '
        'estrategias que trabajan los materiales de la SEP mexicana sobre '
        'pensamiento proporcional.',
    'If 4 notebooks cost €12, 7 notebooks cost €21: first find what one costs '
        '(€3), then multiply. This is reducing to the unit, the most transparent '
        'way to solve a direct proportion. When the quantities are in a simple '
        'ratio, such as going from 6 to 9 people, it is quicker to apply the '
        'constant factor (× 1.5). These are the two strategies taught in the '
        "proportional reasoning materials of Mexico's Ministry of Education (SEP).",
  ),
  rule: const [
    T('Reduce a la unidad: divide el valor conocido entre su cantidad.',
        'Reduce to the unit: divide the known value by its quantity.'),
    T('Multiplica por la cantidad nueva.', 'Multiply by the new quantity.'),
    T('Si las cantidades guardan una relación sencilla (el doble, la mitad, 1,5 '
        'veces), aplica ese factor directamente.',
        'If the quantities are in a simple ratio (double, half, 1.5 times), apply '
        'that factor directly.'),
  ],
  examples: () => [reglaTres(4, 12, 7, _items[0].v), reglaTresFactor(6, 240, 9, _ingredients[0].v)],
  why: const T(
    'En una proporción directa, el valor por unidad es constante: '
        '12 ÷ 4 = 21 ÷ 7 = 3 € por cuaderno. La regla de tres clásica (12 × 7 ÷ 4) '
        'llega al mismo resultado, pero reducir a la unidad deja ver por qué '
        'funciona.',
    'In a direct proportion, the value per unit is constant: 12 ÷ 4 = 21 ÷ 7 = €3 '
        'per notebook. The classic rule of three (12 × 7 ÷ 4) reaches the same '
        'result, but reducing to the unit shows why it works.',
  ),
  whyMath: const [
    T('12 € ÷ 4 = 3 € por cuaderno', '€12 ÷ 4 = €3 per notebook'),
    T('3 € × 7 = 21 € = 12 × 7 ÷ 4', '€3 × 7 = €21 = 12 × 7 ÷ 4'),
  ],
  tip: const T(
    'Antes de aplicarla, comprueba que la relación es directa: si una cantidad '
        'crece, la otra también debe crecer. La investigación didáctica señala que '
        'el error más frecuente es usarla donde no corresponde, como con más '
        'personas pintando, que tardan menos horas (Obando, 2018).',
    'Before using it, check that the relationship is direct: if one quantity '
        'grows, the other must grow too. Research in mathematics education points '
        'out that the most common mistake is to apply it where it does not belong, '
        'as with more people painting a wall, who need fewer hours (Obando, 2018).',
  ),
  sources: const [
    T('SEP México · Pensamiento proporcional (valor unitario y factor constante)',
        'SEP Mexico · Proportional reasoning (unit value and constant factor)'),
    T('G. Obando Zapata (2018) · Regla de tres simple directa: avatares de un algoritmo'),
    T('iProfesional · Regla de tres simple, paso a paso'),
  ],
  levels: const [
    T('Precio por unidad entero', 'Whole price per unit'),
    T('Precio por unidad con céntimos', 'Price per unit with cents'),
    T('Recetas: buscar el factor', 'Recipes: find the factor'),
  ],
  targetSeconds: const [6, 8, 8],
  generate: (Random r, int level) {
    switch (level) {
      case 1:
        final n1 = rint(r, 2, 9);
        int n2;
        do {
          n2 = rint(r, 2, 12);
        } while (n2 == n1);
        return reglaTres(n1, n1 * rint(r, 2, 15), n2, pick(r, _items).v);
      case 2:
        final per = rint(r, 1, 9) + 0.5;
        final n1 = rint(r, 2, 6);
        int n2;
        do {
          n2 = rint(r, 2, 10);
        } while (n2 == n1);
        return reglaTres(n1, n1 * per, n2, pick(r, _items).v, decimal: true);
      default:
        final (n1, n2) = pick(r, _factorPairs);
        return reglaTresFactor(n1, 20 * rint(r, 3, 25), n2, pick(r, _ingredients).v);
    }
  },
);
