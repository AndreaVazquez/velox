import 'dart:math';

import '../../core/format.dart';
import '../../l10n/lang.dart';
import '../models.dart';
import 'util.dart';

// ─── Multiplicación en cruz ─────────────────────────────────────────────────

Problem enCruz(int x, int y) {
  final a = x ~/ 10, b = x % 10, c = y ~/ 10, d = y % 10;
  final r = b * d;
  final rDigit = r % 10;
  final c1 = r ~/ 10;
  final m = a * d + b * c;
  final m2 = m + c1;
  final mDigit = m2 % 10;
  final c2 = m2 ~/ 10;
  final l = a * c + c2;
  final ans = x * y;
  check(l * 100 + mDigit * 10 + rDigit, ans);
  final plusCarry = tr(', más lo que llevas', ', plus the carry');
  final right = tr('Derecha: unidades por unidades.', 'Right: units times units.');
  final carryRight = c1 > 0 ? tr(' Escribes $rDigit y llevas $c1.', ' Write $rDigit and carry $c1.') : '';
  final middle = tr('Centro: los productos en cruz', 'Middle: the cross products');
  final carryMid = c2 > 0 ? tr(' Escribes $mDigit y llevas $c2.', ' Write $mDigit and carry $c2.') : '';
  final left = tr('Izquierda: decenas por decenas', 'Left: tens times tens');
  return Problem(
    techniqueId: 'en_cruz',
    question: '$x × $y',
    answer: ans,
    answerText: fmtInt(ans),
    steps: [
      SolutionStep('$right$carryRight', '$b × $d = {$r}'),
      SolutionStep(
        '$middle${c1 > 0 ? plusCarry : ''}.$carryMid',
        c1 > 0
            ? '$a × $d + $b × $c = ${a * d} + ${b * c} = $m [+ $c1] = {$m2}'
            : '$a × $d + $b × $c = ${a * d} + ${b * c} = {$m}',
      ),
      SolutionStep(
        '$left${c2 > 0 ? plusCarry : ''}.',
        c2 > 0 ? '$a × $c = ${a * c} [+ $c2] = {$l}' : '$a × $c = {$l}',
      ),
      SolutionStep(tr('Resultado.', 'Result.'), '$l [|] $mDigit [|] $rDigit = <${fmtInt(ans)}>'),
    ],
  );
}

bool _hasCarry(int x, int y) {
  final a = x ~/ 10, b = x % 10, c = y ~/ 10, d = y % 10;
  return b * d >= 10 || a * d + b * c + (b * d) ~/ 10 >= 10;
}

final multiplicacionEnCruz = Technique(
  id: 'en_cruz',
  moduleId: 'avanzada',
  symbol: '2×2',
  title: const T('Multiplicación en cruz', 'Vertically and crosswise'),
  tagline: const T('Tres columnas y llevadas de derecha a izquierda.', 'Three columns, carries from right to left.'),
  intro: const T(
    'Es un método general para multiplicar dos números de dos cifras, '
        'conocido en las matemáticas védicas como «vertical y en cruz». El '
        'resultado se construye en tres columnas: las unidades entre sí, los '
        'productos cruzados y las decenas entre sí.',
    'A general method for multiplying two two-digit numbers, known in Vedic '
        'mathematics as "vertically and crosswise". The result is built in three '
        'columns: units times units, the cross products, and tens times tens.',
  ),
  rule: const [
    T('Derecha: multiplica las unidades. En 87 × 46, 7 × 6 = 42: escribes 2 y llevas 4.',
        'Right: multiply the units. In 87 × 46, 7 × 6 = 42: write 2 and carry 4.'),
    T('Centro: suma los productos en cruz y lo que llevas. 8 × 6 + 7 × 4 = 76, '
        'y 76 + 4 = 80: escribes 0 y llevas 8.',
        'Middle: add the cross products and the carry. 8 × 6 + 7 × 4 = 76, and '
        '76 + 4 = 80: write 0 and carry 8.'),
    T('Izquierda: multiplica las decenas y suma lo que llevas. 8 × 4 = 32, y '
        '32 + 8 = 40. Resultado: 4002.',
        'Left: multiply the tens and add the carry. 8 × 4 = 32, and 32 + 8 = 40. '
        'Answer: 4,002.'),
  ],
  examples: () => [enCruz(32, 31), enCruz(87, 46)],
  why: const T(
    'Al desarrollar (10a + b)(10c + d) se obtiene 100ac + 10(ad + bc) + bd. '
        'Cada sumando corresponde a una columna: centenas, decenas y unidades.',
    'Expanding (10a + b)(10c + d) gives 100ac + 10(ad + bc) + bd. Each term '
        'belongs to one column: hundreds, tens and units.',
  ),
  whyMath: const [T('(10a + b)(10c + d)'), T('= 100ac + 10(ad + bc) + bd')],
  tip: const T(
    'Cuando lo domines, prueba a sumar las columnas de izquierda a derecha con '
        'sus ceros: 87 × 46 = 3200 + 760 + 42 = 4002. Así vas diciendo el '
        'resultado mientras lo calculas.',
    'Once you are comfortable with it, try adding the columns from left to right '
        'with their zeros: 87 × 46 = 3,200 + 760 + 42 = 4,002. That way you can say '
        'the answer as you work it out.',
  ),
  sources: const [
    T('Brain Station · How to Calculate Faster than a Calculator #2'),
    T('Brain Station · Fastest Method To Multiply Two Numbers'),
    T('Profe Nicolos · Cómo multiplicar en 3 segundos'),
    T('alfonsoeducador · Multiply in 3 seconds'),
    T('Matemáticas védicas · Urdhva Tiryagbhyam («vertical y en cruz»)',
        'Vedic mathematics · Urdhva Tiryagbhyam ("vertically and crosswise")'),
  ],
  levels: const [
    T('Sin llevadas', 'No carrying'),
    T('Con llevadas', 'With carrying'),
    T('Cualquier pareja', 'Any pair'),
  ],
  targetSeconds: const [6, 10, 14],
  generate: (Random r, int level) {
    switch (level) {
      case 1:
        while (true) {
          final a = rint(r, 1, 4), b = rint(r, 1, 4);
          final c = rint(r, 1, 4), d = rint(r, 1, 4);
          if (b * d < 10 && a * d + b * c < 10) {
            return enCruz(10 * a + b, 10 * c + d);
          }
        }
      case 2:
        while (true) {
          final x = nonRound(r, 12, 59), y = nonRound(r, 12, 59);
          if (_hasCarry(x, y)) return enCruz(x, y);
        }
      default:
        while (true) {
          final x = nonRound(r, 12, 99), y = nonRound(r, 12, 99);
          if (max(x, y) >= 60) return enCruz(x, y);
        }
    }
  },
);

// ─── Método de la base ──────────────────────────────────────────────────────

Problem base(int x, int y, int b) {
  final zeros = b.toString().length - 1;
  final dx = x - b, dy = y - b;
  final left = x + dy;
  final p = dx * dy;
  final ans = x * y;
  check(left * b + p, ans);
  final result = tr('Resultado.', 'Result.');
  final steps = <SolutionStep>[
    SolutionStep(
      tr('Base ${fmtInt(b)}: calcula la distancia de cada número a ella.',
          'Base ${fmtInt(b)}: find how far each number is from it.'),
      '${fmtInt(x)} [→] {${fmtSigned(dx)}}      ${fmtInt(y)} [→] {${fmtSigned(dy)}}',
    ),
    SolutionStep(
      tr('Izquierda: suma a un número la distancia del otro.',
          'Left: take one number and add the distance of the other.'),
      '${fmtInt(x)} ${dy < 0 ? '−' : '+'} ${dy.abs()} = {${fmtInt(left)}}',
    ),
  ];
  if (p >= 0) {
    final carry = p ~/ b;
    final rest = (p % b).toString().padLeft(zeros, '0');
    if (carry == 0) {
      steps
        ..add(SolutionStep(
          tr('Derecha: multiplica las distancias y escríbelo con ${spellCount(zeros)} cifras.',
              'Right: multiply the distances and write the result with ${spellCount(zeros)} digits.'),
          '(${fmtSigned(dx)}) × (${fmtSigned(dy)}) = $p [→] {$rest}',
        ))
        ..add(SolutionStep(result, '${fmtInt(left)} [|] $rest = <${fmtInt(ans)}>'));
    } else {
      steps
        ..add(SolutionStep(
          tr('Derecha: multiplica las distancias. No cabe en ${spellCount(zeros)} cifras: '
              'deja $rest y suma $carry a la izquierda.',
              "Right: multiply the distances. The result doesn't fit in ${spellCount(zeros)} digits: "
              'keep $rest and add $carry to the left part.'),
          '(${fmtSigned(dx)}) × (${fmtSigned(dy)}) = {${fmtInt(p)}}',
        ))
        ..add(SolutionStep(result, '${fmtInt(left)} + $carry [|] $rest = <${fmtInt(ans)}>'));
    }
  } else {
    steps
      ..add(SolutionStep(
        tr('Derecha: las distancias tienen distinto signo, así que su producto es '
            'negativo y hay que restarlo.',
            'Right: the distances have opposite signs, so their product is negative '
            'and has to be subtracted.'),
        '(${fmtSigned(dx)}) × (${fmtSigned(dy)}) = {${fmtInt(p)}}',
      ))
      ..add(SolutionStep(result, '${fmtInt(left * b)} − ${fmtInt(-p)} = <${fmtInt(ans)}>'));
  }
  return Problem(
    techniqueId: 'base',
    question: '${fmtInt(x)} × ${fmtInt(y)}',
    answer: ans,
    answerText: fmtInt(ans),
    steps: steps,
  );
}

final metodoDeLaBase = Technique(
  id: 'base',
  moduleId: 'avanzada',
  symbol: '10ⁿ',
  title: const T('Método de la base', 'Base method'),
  tagline: const T('Para números cercanos a 10, 100 o 1000.', 'For numbers close to 10, 100 or 1,000.'),
  intro: const T(
    'Cuando los dos factores están cerca de una misma potencia de 10, basta '
        'con trabajar con sus distancias a ella. Es el sutra Nikhilam de las '
        'matemáticas védicas, y convierte 98 × 97 en una resta y una '
        'multiplicación de una cifra.',
    'When both factors are close to the same power of 10, you only need their '
        'distances from it. This is the Nikhilam sutra of Vedic mathematics, and it '
        'turns 98 × 97 into a subtraction and a one-digit multiplication.',
  ),
  rule: const [
    T('Elige la base (10, 100, 1000…) y calcula la distancia de cada número a '
        'ella: 98 está a −2 y 97 a −3.',
        'Choose the base (10, 100, 1,000…) and find the distance of each number '
        'from it: 98 is at −2 and 97 at −3.'),
    T('Parte izquierda: suma a uno de los números la distancia del otro: 98 − 3 = 95.',
        'Left part: take one number and add the distance of the other: 98 − 3 = 95.'),
    T('Parte derecha: multiplica las distancias y escribe el resultado con tantas '
        'cifras como ceros tenga la base: (−2) × (−3) = 6, que se escribe 06. '
        'Resultado: 9506.',
        'Right part: multiply the distances and write the result with as many '
        'digits as the base has zeros: (−2) × (−3) = 6, written as 06. '
        'Answer: 9,506.'),
  ],
  examples: () => [base(98, 97, 100), base(103, 107, 100)],
  why: const T(
    'Si x = B + a e y = B + b, entonces x · y = B · (x + b) + a · b. Con '
        'B = 100, la parte izquierda cuenta centenas y la derecha ocupa las dos '
        'últimas cifras.',
    'If x = B + a and y = B + b, then x · y = B · (x + b) + a · b. With B = 100, '
        'the left part counts hundreds and the right part fills the last two digits.',
  ),
  whyMath: const [
    T('x · y = B · (x + b) + a · b'),
    T('98 × 97 = 100 · 95 + 6 = 9506', '98 × 97 = 100 · 95 + 6 = 9,506'),
  ],
  tip: const T(
    'Si el producto de las distancias no cabe en las cifras disponibles, lo '
        'que sobra se suma a la izquierda: 88 × 89 = 77 | 132 = 7832. Y si un '
        'número está por encima de la base y el otro por debajo, el producto de '
        'las distancias es negativo y se resta: 103 × 98 = '
        '10${kThinSpace}100 − 6 = 10${kThinSpace}094.',
    "If the product of the distances doesn't fit in the available digits, the "
        'overflow is added to the left: 88 × 89 = 77 | 132 = 7,832. And if one '
        'number is above the base and the other below, the product of the distances '
        'is negative and is subtracted: 103 × 98 = 10,100 − 6 = 10,094.',
  ),
  sources: const [
    T('Brain Station · How to Calculate Faster than a Calculator (método de la base)',
        'Brain Station · How to Calculate Faster than a Calculator (base method)'),
    T('Don’t Memorise · Fast Vedic Mental Math Tricks, Multiplication 01'),
    T('Matemáticas védicas · Nikhilam Sutra', 'Vedic mathematics · Nikhilam sutra'),
  ],
  levels: const [
    T('Por debajo de 100', 'Below 100'),
    T('Por encima de 100 y cerca de 1000', 'Above 100 and near 1,000'),
    T('A ambos lados de 100', 'Either side of 100'),
  ],
  targetSeconds: const [5, 7, 10],
  generate: (Random r, int level) {
    switch (level) {
      case 1:
        return base(rint(r, 88, 99), rint(r, 88, 99), 100);
      case 2:
        return chance(r, 0.5)
            ? base(rint(r, 101, 115), rint(r, 101, 115), 100)
            : base(rint(r, 990, 999), rint(r, 990, 999), 1000);
      default:
        final above = rint(r, 101, 112);
        final below = rint(r, 88, 99);
        return chance(r, 0.5) ? base(above, below, 100) : base(below, above, 100);
    }
  },
);
