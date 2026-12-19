import 'dart:math';

import '../../core/format.dart';
import '../../l10n/lang.dart';
import '../models.dart';
import 'util.dart';

// ─── Cuadrados que acaban en 5 ──────────────────────────────────────────────

Problem cuadrado5(int a) {
  final n = 10 * a + 5;
  final p = a * (a + 1);
  final ans = n * n;
  check(p * 100 + 25, ans);
  return Problem(
    techniqueId: 'cuadrado_5',
    question: '${fmtInt(n)}²',
    answer: ans,
    answerText: fmtInt(ans),
    steps: [
      SolutionStep(tr('Quita el 5 final.', 'Drop the final 5.'), '${fmtInt(n)} [→] {${fmtInt(a)}}'),
      SolutionStep(
        tr('Multiplica ese número por el siguiente.', 'Multiply that number by the next one.'),
        '${fmtInt(a)} × ${fmtInt(a + 1)} = {${fmtInt(p)}}',
      ),
      SolutionStep(tr('Escribe 25 detrás.', 'Write 25 at the end.'), '${fmtInt(p)} [|] 25 = <${fmtInt(ans)}>'),
    ],
  );
}

final cuadradosEnCinco = Technique(
  id: 'cuadrado_5',
  moduleId: 'cuadrados',
  symbol: '5²',
  title: const T('Cuadrados que acaban en 5', 'Squares ending in 5'),
  tagline: const T('El número por su siguiente, y detrás un 25.', 'The number times the next one, then 25.'),
  intro: const T(
    'Elevar al cuadrado un número acabado en 5 es uno de los trucos más '
        'vistosos y también de los más sencillos: se multiplica lo que va delante '
        'del 5 por el número siguiente y se escribe 25 al final.',
    'Squaring a number that ends in 5 is one of the showiest tricks and also one '
        'of the simplest: multiply the part before the 5 by the next number up and '
        'write 25 at the end.',
  ),
  rule: const [
    T('Quita el 5 final: de 75 queda 7.', 'Drop the final 5: 75 leaves 7.'),
    T('Multiplica ese número por el siguiente: 7 × 8 = 56.', 'Multiply that number by the next one: 7 × 8 = 56.'),
    T('Escribe 25 detrás: 75² = 5625.', 'Write 25 at the end: 75² = 5,625.'),
  ],
  examples: () => [cuadrado5(7), cuadrado5(11)],
  why: const T(
    'Si el número es 10a + 5, su cuadrado es 100a² + 100a + 25, es decir, '
        '100 · a(a + 1) + 25. Las dos últimas cifras son siempre 25 y delante '
        'queda a(a + 1).',
    'If the number is 10a + 5, its square is 100a² + 100a + 25, that is, '
        '100 · a(a + 1) + 25. The last two digits are always 25, and a(a + 1) goes '
        'in front.',
  ),
  whyMath: const [T('(10a + 5)² = 100a² + 100a + 25'), T('= 100 · a(a + 1) + 25')],
  tip: const T(
    'Con tres cifras funciona igual: en 115², delante del 5 queda 11, y '
        '11 × 12 = 132, así que el resultado es 13${kThinSpace}225.',
    'It works the same with three digits: in 115², the part before the 5 is 11, '
        'and 11 × 12 = 132, so the answer is 13,225.',
  ),
  sources: const [
    T('Brain Station · How to Calculate Faster than a Calculator #1'),
    T('Matemáticas con Juan · Calcula más rápido que una calculadora'),
    T('Alexander Bogomolny · Fast Arithmetic Tips (cut-the-knot.org)'),
  ],
  levels: const [T('2 cifras', '2 digits'), T('De 105 a 195', '105 to 195'), T('3 cifras', '3 digits')],
  targetSeconds: const [3, 5, 9],
  generate: (Random r, int level) {
    switch (level) {
      case 1:
        return cuadrado5(rint(r, 1, 9));
      case 2:
        return cuadrado5(rint(r, 10, 19));
      default:
        return cuadrado5(rint(r, 20, 99));
    }
  },
);

// ─── Misma decena, unidades que suman 10 ────────────────────────────────────

Problem sumanDiez(int t, int b, {bool swap = false}) {
  final c = 10 - b;
  final x = 10 * t + b;
  final y = 10 * t + c;
  final p = t * (t + 1);
  final u = b * c;
  final u2 = u.toString().padLeft(2, '0');
  final ans = x * y;
  check(p * 100 + u, ans);
  final head = t >= 10
      ? tr('La parte de delante coincide y las unidades suman 10.',
          'The leading part matches and the units add up to 10.')
      : tr('Las decenas coinciden y las unidades suman 10.', 'The tens match and the units add up to 10.');
  return Problem(
    techniqueId: 'suman_diez',
    question: swap ? '${fmtInt(y)} × ${fmtInt(x)}' : '${fmtInt(x)} × ${fmtInt(y)}',
    answer: ans,
    answerText: fmtInt(ans),
    steps: [
      SolutionStep(head, '$b + $c = 10'),
      SolutionStep(
        t >= 10
            ? tr('Multiplica la parte de delante por su siguiente.', 'Multiply the leading part by the next number.')
            : tr('Multiplica la decena por su siguiente.', 'Multiply the tens digit by the next one.'),
        '$t × ${t + 1} = {${fmtInt(p)}}',
      ),
      SolutionStep(
        u < 10
            ? tr('Multiplica las unidades y añade un cero delante para tener dos cifras.',
                'Multiply the units and add a leading zero so there are two digits.')
            : tr('Multiplica las unidades.', 'Multiply the units.'),
        '$b × $c = {$u2}',
      ),
      SolutionStep(tr('Junta los dos bloques.', 'Put the two blocks together.'),
          '${fmtInt(p)} [|] $u2 = <${fmtInt(ans)}>'),
    ],
  );
}

final unidadesQueSumanDiez = Technique(
  id: 'suman_diez',
  moduleId: 'cuadrados',
  symbol: 'Σ10',
  title: const T('Unidades que suman 10', 'Units that add up to 10'),
  tagline: const T('La decena por su siguiente y, detrás, el producto de las unidades.',
      'The tens digit times the next one, then the product of the units.'),
  intro: const T(
    'Es la generalización del truco anterior. Cuando dos números comparten la '
        'cifra de las decenas y sus unidades suman 10, como 44 y 46 o 67 y 63, el '
        'producto se escribe en dos bloques independientes.',
    'This generalizes the previous trick. When two numbers share the tens digit '
        'and their units add up to 10, like 44 and 46 or 67 and 63, the product is '
        'written in two independent blocks.',
  ),
  rule: const [
    T('Comprueba que las decenas coinciden y que las unidades suman 10.',
        'Check that the tens match and the units add up to 10.'),
    T('Multiplica la decena por su siguiente: en 44 × 46, 4 × 5 = 20.',
        'Multiply the tens digit by the next number: in 44 × 46, 4 × 5 = 20.'),
    T('Multiplica las unidades y escribe el resultado detrás, siempre con dos '
        'cifras: 4 × 6 = 24, así que 44 × 46 = 2024.',
        'Multiply the units and write the result after it, always with two digits: '
        '4 × 6 = 24, so 44 × 46 = 2,024.'),
  ],
  examples: () => [sumanDiez(4, 4), sumanDiez(4, 1)],
  why: const T(
    'Si las unidades b y c suman 10, el producto (10a + b)(10a + c) vale '
        '100a² + 10a(b + c) + bc = 100a(a + 1) + bc. Por eso el resultado se '
        'divide en dos bloques.',
    'If the units b and c add up to 10, the product (10a + b)(10a + c) equals '
        '100a² + 10a(b + c) + bc = 100a(a + 1) + bc. That is why the result splits '
        'into two blocks.',
  ),
  whyMath: const [
    T('(10a + b)(10a + c), con b + c = 10', '(10a + b)(10a + c), with b + c = 10'),
    T('= 100 · a(a + 1) + b · c'),
  ],
  tip: const T(
    'Si el producto de las unidades tiene una sola cifra, añade un cero '
        'delante: 41 × 49 = 20 | 09 = 2009.',
    'If the product of the units has a single digit, put a zero in front: '
        '41 × 49 = 20 | 09 = 2,009.',
  ),
  sources: const [
    T('Brain Station · How to Calculate Faster than a Calculator #1'),
    T('Matemáticas con Juan · Calcula más rápido que una calculadora'),
  ],
  levels: const [
    T('Decenas del 1 al 5', 'Tens 1 to 5'),
    T('Decenas del 5 al 9', 'Tens 5 to 9'),
    T('3 cifras', '3 digits'),
  ],
  targetSeconds: const [4, 5, 8],
  generate: (Random r, int level) {
    int b;
    do {
      b = rint(r, 1, 9);
    } while (b == 5 && chance(r, 0.7));
    final swap = chance(r, 0.5);
    switch (level) {
      case 1:
        return sumanDiez(rint(r, 1, 5), b, swap: swap);
      case 2:
        return sumanDiez(rint(r, 5, 9), b, swap: swap);
      default:
        return sumanDiez(rint(r, 10, 19), b, swap: swap);
    }
  },
);

// ─── Números de la misma decena ─────────────────────────────────────────────

Problem mismaDecena(int t, int a, int b) {
  final d = 10 * t;
  final x = d + a;
  final y = d + b;
  final s = x + b;
  final sd = s * d;
  final ab = a * b;
  final ans = x * y;
  check(sd + ab, ans);
  return Problem(
    techniqueId: 'misma_decena',
    question: '$x × $y',
    answer: ans,
    answerText: fmtInt(ans),
    steps: [
      SolutionStep(tr('Suma al primero las unidades del segundo.', 'Add the units of the second number to the first.'),
          '$x + {$b} = $s'),
      SolutionStep(tr('Multiplica por la decena.', 'Multiply by the tens value.'), '$s × {$d} = ${fmtInt(sd)}'),
      SolutionStep(tr('Multiplica las unidades.', 'Multiply the units.'), '$a × $b = {$ab}'),
      SolutionStep(tr('Suma los dos resultados.', 'Add the two results.'), '${fmtInt(sd)} + {$ab} = <${fmtInt(ans)}>'),
    ],
  );
}

final mismaDecenaTecnica = Technique(
  id: 'misma_decena',
  moduleId: 'cuadrados',
  symbol: '↔',
  title: const T('Misma decena', 'Same tens'),
  tagline: const T('Suma al primero las unidades del segundo y corrige.',
      "Add the second number's units to the first, then correct."),
  intro: const T(
    'Para multiplicar dos números de la misma decena, como 14 × 15 o 23 × 26, '
        'hay un esquema fijo: se suman al primero las unidades del segundo, se '
        'multiplica por la decena y se añade el producto de las unidades. Con los '
        'números del 11 al 19 se hace en un par de segundos.',
    'To multiply two numbers in the same ten, like 14 × 15 or 23 × 26, there is a '
        'fixed pattern: add the units of the second number to the first, multiply '
        'by the tens value and add the product of the units. For numbers from 11 '
        'to 19 it takes a couple of seconds.',
  ),
  rule: const [
    T('Suma al primer número las unidades del segundo: 14 + 5 = 19.',
        'Add the units of the second number to the first: 14 + 5 = 19.'),
    T('Multiplica por la decena: 19 × 10 = 190.', 'Multiply by the tens value: 19 × 10 = 190.'),
    T('Suma el producto de las unidades: 4 × 5 = 20, y 190 + 20 = 210.',
        'Add the product of the units: 4 × 5 = 20, and 190 + 20 = 210.'),
  ],
  examples: () => [mismaDecena(1, 4, 5), mismaDecena(2, 3, 6)],
  why: const T(
    'Con una decena d, el producto (d + a)(d + b) vale d · (d + a + b) + a · b. '
        'Para los números del 11 al 19, d = 10 y basta con añadir un cero y sumar '
        'el producto de las unidades.',
    'With a tens value d, the product (d + a)(d + b) equals d · (d + a + b) + a · b. '
        'For the numbers from 11 to 19, d = 10, so you only add a zero and then '
        'the product of the units.',
  ),
  whyMath: const [T('(d + a)(d + b) = d · (d + a + b) + a · b'), T('14 × 15 = 10 · 19 + 20 = 210')],
  tip: const T(
    'En las decenas del veinte o del treinta, el paso central se convierte en '
        'una multiplicación por 20 o por 30: 23 × 26 = 29 × 20 + 18 = 598.',
    'In the twenties or thirties, the middle step becomes a multiplication by 20 '
        'or 30: 23 × 26 = 29 × 20 + 18 = 598.',
  ),
  sources: const [
    T('Matemáticas con Juan · Cómo multiplicar números de dos cifras'),
    T('Arthur Benjamin · Secrets of Mental Math, método de los números cercanos',
        'Arthur Benjamin · Secrets of Mental Math, close-together method'),
  ],
  levels: const [
    T('Del 11 al 19', '11 to 19'),
    T('Del 21 al 59', '21 to 59'),
    T('Del 61 al 99', '61 to 99'),
  ],
  targetSeconds: const [4, 7, 10],
  generate: (Random r, int level) {
    final t = switch (level) {
      1 => 1,
      2 => rint(r, 2, 5),
      _ => rint(r, 6, 9),
    };
    final a = rint(r, 1, 9);
    int b;
    do {
      b = rint(r, 1, 9);
    } while (b == a && chance(r, 0.8));
    return mismaDecena(t, a, b);
  },
);

// ─── Cuadrado de cualquier número de dos cifras ─────────────────────────────

Problem cuadradoDos(int n) {
  if (n > 100) return _cuadradoCerca100(n);
  final a = n ~/ 10;
  final b = n % 10;
  final r = b * b;
  final rDigit = r % 10;
  final c1 = r ~/ 10;
  final m = 2 * a * b;
  final m2 = m + c1;
  final mDigit = m2 % 10;
  final c2 = m2 ~/ 10;
  final l = a * a + c2;
  final ans = n * n;
  check(l * 100 + mDigit * 10 + rDigit, ans);

  // Benjamin: go up and down to the nearest multiple of ten.
  final d = b <= 5 ? b : 10 - b;
  final round = b <= 5 ? n - d : n + d;
  final other = b <= 5 ? n + d : n - d;
  final prod = round * other;
  check(prod + d * d, ans);

  final carryRight = c1 > 0 ? tr(' Escribes $rDigit y llevas $c1.', ' Write $rDigit and carry $c1.') : '';
  final carryMid = c2 > 0 ? tr(' Escribes $mDigit y llevas $c2.', ' Write $mDigit and carry $c2.') : '';
  final plusCarry = tr(', más lo que llevas', ', plus the carry');
  final middle = tr('Centro: el doble producto de las cifras', 'Middle: twice the product of the digits');
  final left = tr('Izquierda: el cuadrado de la primera cifra', 'Left: the square of the first digit');
  return Problem(
    techniqueId: 'cuadrado_dos',
    question: '$n²',
    answer: ans,
    answerText: fmtInt(ans),
    steps: [
      SolutionStep(
        tr('Derecha: el cuadrado de la segunda cifra.', 'Right: the square of the second digit.') + carryRight,
        '$b² = {$r}',
      ),
      SolutionStep(
        '$middle${c1 > 0 ? plusCarry : ''}.$carryMid',
        c1 > 0 ? '2 × $a × $b = $m [+ $c1] = {$m2}' : '2 × $a × $b = {$m}',
      ),
      SolutionStep(
        '$left${c2 > 0 ? plusCarry : ''}.',
        c2 > 0 ? '$a² = ${a * a} [+ $c2] = {$l}' : '$a² = {$l}',
      ),
      SolutionStep(tr('Resultado.', 'Result.'), '$l [|] $mDigit [|] $rDigit = <${fmtInt(ans)}>'),
      SolutionStep(
        tr('Otra forma, la de Benjamin: sube y baja $d hasta una decena exacta.',
            "Another way, Benjamin's: move $d up and down to a round ten."),
        '$round × $other + $d² = ${fmtInt(prod)} + ${d * d} = <${fmtInt(ans)}>',
      ),
    ],
  );
}

Problem _cuadradoCerca100(int n) {
  final d = n - 100;
  final s = n + d;
  final dd = d * d;
  final ans = n * n;
  check(s * 100 + dd, ans);
  return Problem(
    techniqueId: 'cuadrado_dos',
    question: '$n²',
    answer: ans,
    answerText: fmtInt(ans),
    steps: [
      SolutionStep(tr('$n está $d por encima de 100.', '$n is $d above 100.'), '$n = 100 + {$d}'),
      SolutionStep(
        tr('Súmale esa distancia y multiplica por 100.', 'Add that distance to it and multiply by 100.'),
        '($n + $d) × 100 = {${fmtInt(s * 100)}}',
      ),
      SolutionStep(
        tr('Suma el cuadrado de la distancia.', 'Add the square of the distance.'),
        '${fmtInt(s * 100)} + $d² = ${fmtInt(s * 100)} + {$dd} = <${fmtInt(ans)}>',
      ),
    ],
  );
}

final cuadradoDosCifras = Technique(
  id: 'cuadrado_dos',
  moduleId: 'cuadrados',
  symbol: 'x²',
  title: const T('Cuadrados de dos cifras', 'Squaring two-digit numbers'),
  tagline: const T('Primera al cuadrado, doble producto y segunda al cuadrado.',
      'First digit squared, twice the product, second digit squared.'),
  intro: const T(
    'Hay dos métodos. El primero construye el resultado en tres columnas: el '
        'cuadrado de la primera cifra, el doble del producto de las dos y el '
        'cuadrado de la segunda. El segundo, el que usa Arthur Benjamin en sus '
        'espectáculos, sube y baja el número hasta una decena exacta.',
    'There are two methods. The first builds the result in three columns: the '
        'square of the first digit, twice the product of both digits and the square '
        'of the second. The second, the one Arthur Benjamin uses on stage, moves '
        'the number up and down to a round ten.',
  ),
  rule: const [
    T('Derecha: el cuadrado de la segunda cifra. En 87², 7² = 49: escribes 9 y llevas 4.',
        'Right: the square of the second digit. In 87², 7² = 49: write 9 and carry 4.'),
    T('Centro: el doble producto de las cifras, más lo que llevas. 2 × 8 × 7 = 112, '
        'y 112 + 4 = 116: escribes 6 y llevas 11.',
        'Middle: twice the product of the digits, plus the carry. 2 × 8 × 7 = 112, '
        'and 112 + 4 = 116: write 6 and carry 11.'),
    T('Izquierda: el cuadrado de la primera cifra, más lo que llevas. 8² = 64, y '
        '64 + 11 = 75. Resultado: 7569.',
        'Left: the square of the first digit, plus the carry. 8² = 64, and '
        '64 + 11 = 75. Answer: 7,569.'),
  ],
  examples: () => [cuadradoDos(42), cuadradoDos(87)],
  why: const T(
    'Es el cuadrado de un binomio: (10a + b)² = 100a² + 2 · 10ab + b², y cada '
        'término ocupa su columna. El método de Benjamin se basa en otra '
        'identidad: n² = (n + d)(n − d) + d².',
    'It is the square of a binomial: (10a + b)² = 100a² + 2 · 10ab + b², and each '
        "term has its own column. Benjamin's method rests on another identity: "
        'n² = (n + d)(n − d) + d².',
  ),
  whyMath: const [T('(10a + b)² = 100a² + 20ab + b²'), T('n² = (n + d)(n − d) + d²')],
  tip: const T(
    'Con el método de Benjamin, toma como d la distancia a la decena más '
        'cercana: 87² = 90 × 84 + 3² = 7560 + 9 = 7569.',
    "With Benjamin's method, choose d as the distance to the nearest ten: "
        '87² = 90 × 84 + 3² = 7,560 + 9 = 7,569.',
  ),
  sources: const [
    T('Brain Station · Square any 2 digit number in 3 seconds'),
    T('Arthur Benjamin · Secrets of Mental Math (cuadrados por redondeo)',
        'Arthur Benjamin · Secrets of Mental Math (squaring by rounding)'),
  ],
  levels: const [
    T('Del 11 al 39', '11 to 39'),
    T('Del 41 al 99', '41 to 99'),
    T('Del 101 al 125', '101 to 125'),
  ],
  targetSeconds: const [7, 10, 12],
  generate: (Random r, int level) {
    switch (level) {
      case 1:
        return cuadradoDos(nonRound(r, 11, 39));
      case 2:
        return cuadradoDos(nonRound(r, 41, 99));
      default:
        return cuadradoDos(nonRound(r, 101, 125));
    }
  },
);
