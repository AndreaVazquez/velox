import 'dart:math';

import '../../core/format.dart';
import '../../l10n/lang.dart';
import '../models.dart';
import 'util.dart';

// ─── Dividir de izquierda a derecha ─────────────────────────────────────────

Problem divisionIzq(int q, int m) {
  final n = q * m;
  final parts = placeParts(q);
  var rest = n;
  final steps = <SolutionStep>[];
  for (var i = 0; i < parts.length; i++) {
    final p = parts[i];
    final chunk = p * m;
    final next = rest - chunk;
    steps.add(SolutionStep(
      i == 0
          ? tr('Quita ${fmtInt(chunk)}, que son $m × ${fmtInt(p)}.',
              'Take away ${fmtInt(chunk)}, which is $m × ${fmtInt(p)}.')
          : tr('De lo que queda, quita ${fmtInt(chunk)}, que son $m × ${fmtInt(p)}.',
              'From what is left, take away ${fmtInt(chunk)}, which is $m × ${fmtInt(p)}.'),
      '${fmtInt(rest)} − {${fmtInt(chunk)}} = ${fmtInt(next)}',
    ));
    rest = next;
  }
  check(rest, 0);
  steps.add(SolutionStep(
    tr('Suma cuántas veces has quitado el $m.', 'Add up how many times you took away $m.'),
    '${parts.map(fmtInt).join(' + ')} = <${fmtInt(q)}>',
  ));
  return Problem(
    techniqueId: 'division_izq',
    question: '${fmtInt(n)} ÷ $m',
    answer: q,
    answerText: fmtInt(q),
    steps: steps,
  );
}

final dividirIzquierda = Technique(
  id: 'division_izq',
  moduleId: 'division',
  symbol: '÷',
  title: const T('Dividir por partes', 'Dividing in chunks'),
  tagline: const T('Quita múltiplos cómodos del divisor y cuenta cuántos has quitado.',
      'Take away easy multiples of the divisor and count them.'),
  intro: const T(
    'Para dividir de cabeza conviene pensar cuántas veces cabe el divisor en '
        'partes cómodas del dividendo. En 846 ÷ 6 se quitan primero 600, que son '
        'cien veces 6; después 240, cuarenta veces 6, y por último 6. El cociente '
        'es la suma: 141. Es el método de los cocientes parciales («chunking»), que '
        'las escuelas británicas adoptaron a finales de los noventa por ser más '
        'flexible que la división tradicional.',
    'To divide in your head, think about how many times the divisor fits into '
        'convenient parts of the number. In 846 ÷ 6 you first take away 600, which '
        'is a hundred 6s; then 240, forty 6s; and finally 6. The quotient is the '
        'sum: 141. This is the partial quotients method, or "chunking", which '
        'British schools adopted in the late 1990s as a more flexible alternative '
        'to long division.',
  ),
  rule: const [
    T('Busca el mayor múltiplo redondo del divisor que quepa: 6 × 100 = 600.',
        'Find the largest round multiple of the divisor that fits: 6 × 100 = 600.'),
    T('Réstalo y repite con lo que queda: de 246 se quitan 6 × 40 = 240.',
        'Subtract it and repeat with what is left: from 246, take away 6 × 40 = 240.'),
    T('Suma los multiplicadores que has usado: 100 + 40 + 1 = 141.',
        'Add up the multipliers you used: 100 + 40 + 1 = 141.'),
  ],
  examples: () => [divisionIzq(14, 6), divisionIzq(136, 7)],
  why: const T(
    'Dividir es averiguar cuántas veces cabe el divisor. Si 846 = 600 + 240 + 6, '
        'el 6 cabe 100 veces en la primera parte, 40 en la segunda y 1 en la '
        'tercera.',
    'Dividing means finding how many times the divisor fits. If '
        '846 = 600 + 240 + 6, then 6 fits 100 times into the first part, 40 times '
        'into the second and once into the third.',
  ),
  whyMath: const [T('846 = 600 + 240 + 6'), T('846 ÷ 6 = 100 + 40 + 1 = 141')],
  tip: const T(
    'Comprueba el resultado multiplicando: 141 × 6 = 846. Con el método por '
        'partes es inmediato.',
    'Check the result by multiplying: 141 × 6 = 846. With the method of '
        'multiplying in parts it takes a moment.',
  ),
  sources: const [
    T('Wikipedia · Chunking (division): cocientes parciales de la National Numeracy Strategy británica',
        'Wikipedia · Chunking (division): partial quotients in the UK National Numeracy Strategy'),
  ],
  levels: const [
    T('2 cifras ÷ 1 cifra', '2 digits ÷ 1 digit'),
    T('3 cifras ÷ 1 cifra', '3 digits ÷ 1 digit'),
    T('4 cifras ÷ 1 cifra', '4 digits ÷ 1 digit'),
  ],
  targetSeconds: const [5, 8, 12],
  generate: (Random r, int level) {
    switch (level) {
      case 1:
        final m = rint(r, 3, 7);
        return divisionIzq(nonRound(r, 11, 99 ~/ m), m);
      case 2:
        final m = rint(r, 3, 9);
        return divisionIzq(nonRound(r, max(21, (100 / m).ceil()), 999 ~/ m), m);
      default:
        final m = rint(r, 3, 9);
        return divisionIzq(nonRound(r, (1000 / m).ceil(), 9999 ~/ m), m);
    }
  },
);

// ─── Dividir entre 5 y entre 25 ─────────────────────────────────────────────

Problem entreCinco(int n, int d) {
  assert(d == 5 || d == 25);
  late final List<SolutionStep> steps;
  late final num ans;
  if (d == 5) {
    final dbl = n * 2;
    ans = normalize(dbl / 10);
    steps = [
      SolutionStep(tr('Duplica el número.', 'Double the number.'), '${fmtInt(n)} × 2 = {${fmtInt(dbl)}}'),
      SolutionStep(
        tr('Divide entre 10: la coma se mueve un lugar a la izquierda.',
            'Divide by 10: the decimal point moves one place to the left.'),
        '${fmtInt(dbl)} ÷ 10 = <${fmtNum(ans)}>',
      ),
    ];
  } else {
    final quad = n * 4;
    ans = normalize(quad / 100);
    steps = [
      SolutionStep(
        tr('Multiplica por 4: el doble del doble.', 'Multiply by 4: double, then double again.'),
        '${fmtInt(n)} × 2 = ${fmtInt(n * 2)}   [→]   ${fmtInt(n * 2)} × 2 = {${fmtInt(quad)}}',
      ),
      SolutionStep(
        tr('Divide entre 100: la coma se mueve dos lugares.', 'Divide by 100: the decimal point moves two places.'),
        '${fmtInt(quad)} ÷ 100 = <${fmtNum(ans)}>',
      ),
    ];
  }
  check(ans, n / d);
  return Problem(
    techniqueId: 'entre_cinco',
    question: '${fmtInt(n)} ÷ $d',
    answer: ans,
    answerText: fmtNum(ans),
    decimalInput: true,
    steps: steps,
  );
}

final dividirEntreCinco = Technique(
  id: 'entre_cinco',
  moduleId: 'division',
  symbol: '÷5',
  title: const T('Dividir entre 5 y entre 25', 'Dividing by 5 and 25'),
  tagline: const T('Duplica o cuadruplica y mueve la coma.', 'Double or quadruple, then move the decimal point.'),
  intro: const T(
    'Dividir entre 5 es lo mismo que multiplicar por 2 y dividir entre 10, y '
        'dividir entre 10 solo supone mover la coma. Con 25 ocurre algo parecido: '
        'se multiplica por 4 y se divide entre 100.',
    'Dividing by 5 is the same as multiplying by 2 and dividing by 10, and '
        'dividing by 10 only means moving the decimal point. Something similar '
        'happens with 25: multiply by 4 and divide by 100.',
  ),
  rule: const [
    T('÷ 5: duplica el número: 234 × 2 = 468.', '÷ 5: double the number: 234 × 2 = 468.'),
    T('Mueve la coma un lugar a la izquierda: 46,8.', 'Move the decimal point one place to the left: 46.8.'),
    T('÷ 25: multiplica por 4 y mueve la coma dos lugares: 47 × 4 = 188, así que 47 ÷ 25 = 1,88.',
        '÷ 25: multiply by 4 and move the point two places: 47 × 4 = 188, so 47 ÷ 25 = 1.88.'),
  ],
  examples: () => [entreCinco(234, 5), entreCinco(47, 25)],
  why: const T(
    'Como 5 = 10 ÷ 2, dividir entre 5 equivale a dividir entre 10 y '
        'multiplicar por 2. El orden da igual, y duplicar primero permite dejar '
        'los decimales para el final.',
    'Since 5 = 10 ÷ 2, dividing by 5 is the same as dividing by 10 and '
        'multiplying by 2. The order does not matter, and doubling first leaves the '
        'decimals until the end.',
  ),
  whyMath: const [T('234 ÷ 5 = 234 × 2 ÷ 10'), T('= 468 ÷ 10 = 46,8', '= 468 ÷ 10 = 46.8')],
  tip: const T(
    'Duplica de izquierda a derecha: 7643 × 2 = 14${kThinSpace}000 + 1200 + 80 + 6 '
        '= 15${kThinSpace}286. Después basta con colocar la coma: 1528,6.',
    'Double from left to right: 7,643 × 2 = 14,000 + 1,200 + 80 + 6 = 15,286. '
        'Then place the decimal point: 1,528.6.',
  ),
  sources: const [T('Brain Station · How to Calculate Faster than a Calculator #2')],
  levels: const [
    T('Hasta 3 cifras ÷ 5', 'Up to 3 digits ÷ 5'),
    T('4 cifras ÷ 5', '4 digits ÷ 5'),
    T('÷ 25'),
  ],
  targetSeconds: const [5, 7, 8],
  generate: (Random r, int level) {
    switch (level) {
      case 1:
        int n;
        do {
          n = rint(r, 11, 999);
        } while (n % 5 == 0 && chance(r, 0.7));
        return entreCinco(n, 5);
      case 2:
        return entreCinco(rint(r, 1001, 9999), 5);
      default:
        int n;
        do {
          n = rint(r, 11, 999);
        } while (n % 25 == 0);
        return entreCinco(n, 25);
    }
  },
);

// ─── La prueba del nueve ────────────────────────────────────────────────────

List<SolutionStep> _reduceSteps(List<int> digits) {
  var s = digitSum(digits);
  final steps = <SolutionStep>[
    SolutionStep(tr('Suma las cifras.', 'Add the digits.'), '${digits.join(' + ')} = {$s}'),
  ];
  final chain = <String>[];
  while (s >= 10) {
    final ds = digitsOf(s);
    s = digitSum(ds);
    chain.add('${ds.join(' + ')} = $s');
  }
  if (chain.isNotEmpty) {
    steps.add(SolutionStep(
      tr('Como tiene varias cifras, vuelve a sumarlas.', 'It has more than one digit, so add them again.'),
      chain.join('   [→]   '),
    ));
  }
  return steps;
}

Problem restoNueve(int n) {
  final steps = _reduceSteps(digitsOf(n));
  final reduced = 1 + (n - 1) % 9;
  final ans = n % 9;
  check(reduced % 9, ans);
  final word = tr('resto', 'remainder');
  steps.add(reduced == 9
      ? SolutionStep(tr('Un 9 equivale a resto 0.', 'A 9 means a remainder of 0.'), '$word <0>')
      : SolutionStep(tr('Lo que queda es el resto.', 'What is left is the remainder.'), '$word <$ans>'));
  return Problem(
    techniqueId: 'prueba_nueve',
    question: '${fmtInt(n)} ÷ 9',
    prompt: tr('¿Qué resto deja?', 'What is the remainder?'),
    answer: ans,
    answerText: '$ans',
    steps: steps,
  );
}

Problem _faltaSteps({
  required String question,
  required String prompt,
  required List<int> visible,
  required int missing,
  required String sumText,
}) {
  final s = digitSum(visible);
  final next = s + missing;
  check(next % 9, 0);
  return Problem(
    techniqueId: 'prueba_nueve',
    question: question,
    prompt: prompt,
    answer: missing,
    answerText: '$missing',
    steps: [
      SolutionStep(sumText, '${visible.join(' + ')} = {$s}'),
      SolutionStep(
        tr('El siguiente múltiplo de 9 es $next: la diferencia es la cifra que falta.',
            'The next multiple of 9 is $next: the difference is the missing digit.'),
        '$next − $s = <$missing>',
      ),
    ],
  );
}

/// [digits] is a multiple of 9; the digit at [hidden] is replaced by "?".
Problem cifraFalta(List<int> digits, int hidden) {
  final visible = [for (var i = 0; i < digits.length; i++) if (i != hidden) digits[i]];
  final question = [
    for (var i = 0; i < digits.length; i++) i == hidden ? '{?}' : '${digits[i]}',
  ].join();
  return _faltaSteps(
    question: question,
    prompt: tr('Es múltiplo de 9. ¿Qué cifra falta?', 'It is a multiple of 9. Which digit is missing?'),
    visible: visible,
    missing: digits[hidden],
    sumText: tr('Suma las cifras que ves.', 'Add the digits you can see.'),
  );
}

/// Arthur Benjamin's trick: six of the seven digits of a multiple of 9.
Problem trucoBenjamin(List<int> shown, int missing) => _faltaSteps(
      question: shown.join(' '),
      prompt: tr('Seis cifras de un múltiplo de 9 de siete cifras, desordenadas. ¿Cuál falta?',
          'Six digits of a seven-digit multiple of 9, shuffled. Which one is missing?'),
      visible: shown,
      missing: missing,
      sumText: tr('Suma las seis cifras.', 'Add the six digits.'),
    );

final pruebaDelNueve = Technique(
  id: 'prueba_nueve',
  moduleId: 'division',
  symbol: '9',
  title: const T('Prueba del nueve', 'Casting out nines'),
  tagline: const T('Comprueba resultados sumando cifras.', 'Check results by adding digits.'),
  intro: const T(
    'Un número y la suma de sus cifras dejan el mismo resto al dividirlos '
        'entre 9. Esa propiedad permite comprobar operaciones en unos segundos y '
        'explica uno de los números de Arthur Benjamin: adivinar qué cifra falta '
        'en un múltiplo de 9.',
    'A number and the sum of its digits leave the same remainder when divided '
        'by 9. That property lets you check a calculation in a few seconds, and it '
        "explains one of Arthur Benjamin's stage tricks: guessing the missing digit "
        'of a multiple of 9.',
  ),
  rule: const [
    T('Suma las cifras del número; si el resultado tiene varias cifras, vuelve a sumarlas.',
        'Add the digits of the number; if the result has more than one digit, add them again.'),
    T('Lo que queda es el resto de dividir entre 9. Si sale 9, el resto es 0.',
        'What is left is the remainder after dividing by 9. If you get 9, the remainder is 0.'),
    T('En un múltiplo de 9, la suma de las cifras también es múltiplo de 9: la '
        'cifra que falta es la que completa el siguiente múltiplo.',
        'In a multiple of 9, the digit sum is also a multiple of 9: the missing digit '
        'is the one that makes up the next multiple.'),
  ],
  examples: () => [restoNueve(4582), cifraFalta(const [3, 7, 3, 5], 2)],
  why: const T(
    '10, 100 y 1000 dejan resto 1 al dividirlos entre 9. Por eso '
        '4582 = 4 · 1000 + 5 · 100 + 8 · 10 + 2 deja el mismo resto que '
        '4 + 5 + 8 + 2.',
    '10, 100 and 1,000 all leave a remainder of 1 when divided by 9. So '
        '4,582 = 4 · 1,000 + 5 · 100 + 8 · 10 + 2 leaves the same remainder as '
        '4 + 5 + 8 + 2.',
  ),
  whyMath: const [
    T('4582 → 4 + 5 + 8 + 2 = 19', '4,582 → 4 + 5 + 8 + 2 = 19'),
    T('19 → 1 + 9 = 10 → 1 + 0 = 1'),
  ],
  tip: const T(
    'Para comprobar una multiplicación, reduce los factores y el resultado. En '
        '347 × 28 = 9716, 347 se reduce a 5 y 28 a 1, y 5 × 1 = 5; 9716 también se '
        'reduce a 5. La prueba no detecta todos los errores, como dos cifras '
        'intercambiadas, pero sí la mayoría.',
    'To check a multiplication, reduce the factors and the result. In '
        '347 × 28 = 9,716, 347 reduces to 5 and 28 to 1, and 5 × 1 = 5; 9,716 also '
        'reduces to 5. The check misses some errors, such as two swapped digits, '
        'but catches most of them.',
  ),
  sources: const [
    T('Arthur Benjamin · Lightning calculation and other «mathemagic» (TED)',
        'Arthur Benjamin · Lightning calculation and other "mathemagic" (TED)'),
    T('Prueba del nueve, método clásico de comprobación', 'Casting out nines, a classical checking method'),
  ],
  levels: const [
    T('Resto entre 9', 'Remainder by 9'),
    T('La cifra que falta', 'The missing digit'),
    T('El truco de Benjamin', "Benjamin's trick"),
  ],
  targetSeconds: const [5, 6, 7],
  generate: (Random r, int level) {
    switch (level) {
      case 1:
        return restoNueve(rint(r, 1000, 99999));
      case 2:
        while (true) {
          final k = pick(r, const [4, 5]);
          final hidden = rint(r, 0, k - 1);
          final digits = [for (var i = 0; i < k; i++) rint(r, i == 0 ? 1 : 0, 9)];
          digits[hidden] = 0;
          final need = (9 - digitSum(digits) % 9) % 9;
          if (need >= 1 && need <= 8) {
            digits[hidden] = need;
            return cifraFalta(digits, hidden);
          }
        }
      default:
        while (true) {
          final m = 9 * rint(r, 111112, 1111111);
          final digits = digitsOf(m);
          final candidates = [
            for (var i = 0; i < digits.length; i++)
              if (digits[i] >= 1 && digits[i] <= 8) i,
          ];
          if (candidates.isEmpty) continue;
          final hidden = pick(r, candidates);
          final shown = [for (var i = 0; i < digits.length; i++) if (i != hidden) digits[i]]
            ..shuffle(r);
          return trucoBenjamin(shown, digits[hidden]);
        }
    }
  },
);
