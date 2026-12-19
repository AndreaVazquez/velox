import 'dart:math';

import '../../core/format.dart';
import '../../l10n/lang.dart';
import '../models.dart';
import 'util.dart';

// ─── Multiplicar por partes ─────────────────────────────────────────────────

Problem porPartes(int a, int m) {
  final parts = placeParts(a);
  final ans = a * m;
  final steps = <SolutionStep>[
    if (parts.length > 1)
      SolutionStep(
        tr('Descompón ${fmtInt(a)}.', 'Split ${fmtInt(a)}.'),
        '${fmtInt(a)} = ${parts.map(fmtInt).join(' + ')}',
      ),
  ];
  var acc = 0;
  for (var i = 0; i < parts.length; i++) {
    final p = parts[i];
    final prod = p * m;
    final last = i == parts.length - 1;
    if (i == 0) {
      steps.add(SolutionStep(
        tr('Multiplica la parte mayor.', 'Multiply the largest part.'),
        '{${fmtInt(p)}} × $m = ${last ? '<${fmtInt(prod)}>' : fmtInt(prod)}',
      ));
      acc = prod;
    } else {
      final next = acc + prod;
      steps.add(SolutionStep(
        last
            ? tr('Multiplica la última parte y súmala.', 'Multiply the last part and add it.')
            : tr('Multiplica la siguiente parte y súmala.', 'Multiply the next part and add it.'),
        '{${fmtInt(p)}} × $m = ${fmtInt(prod)}   [→]   '
            '${fmtInt(acc)} + ${fmtInt(prod)} = '
            '${last ? '<${fmtInt(next)}>' : fmtInt(next)}',
      ));
      acc = next;
    }
  }
  check(acc, ans);
  return Problem(
    techniqueId: 'por_partes',
    question: '${fmtInt(a)} × $m',
    answer: ans,
    answerText: fmtInt(ans),
    steps: steps,
  );
}

final multiplicarPorPartes = Technique(
  id: 'por_partes',
  moduleId: 'atajos',
  symbol: '×',
  title: const T('Multiplicar por partes', 'Multiplying in parts'),
  tagline: const T('Descompón, multiplica cada parte y suma.', 'Split, multiply each part, add up.'),
  intro: const T(
    'Es el método general para multiplicar de cabeza por un número de una '
        'cifra. El número grande se descompone en centenas, decenas y unidades, '
        'se multiplica cada parte y los resultados se suman de izquierda a '
        'derecha.',
    'This is the general method for multiplying by a one-digit number in your '
        'head. You split the larger number into hundreds, tens and units, multiply '
        'each part and add the results from left to right.',
  ),
  rule: const [
    T('Descompón el número grande: 47 = 40 + 7.', 'Split the larger number: 47 = 40 + 7.'),
    T('Multiplica primero la parte mayor: 40 × 6 = 240.', 'Multiply the largest part first: 40 × 6 = 240.'),
    T('Multiplica la siguiente parte y súmala a lo que llevas: 7 × 6 = 42, y 240 + 42 = 282.',
        'Multiply the next part and add it to what you have: 7 × 6 = 42, and 240 + 42 = 282.'),
  ],
  examples: () => [porPartes(47, 6), porPartes(326, 7)],
  why: const T(
    'Es la propiedad distributiva: multiplicar una suma equivale a '
        'multiplicar cada sumando y sumar los resultados. Trabajar de izquierda a '
        'derecha permite ir diciendo la respuesta a medida que se obtiene.',
    'This is the distributive property: multiplying a sum is the same as '
        'multiplying each part and adding the results. Working from left to right '
        'lets you say the answer as it comes.',
  ),
  whyMath: const [T('47 × 6 = (40 + 7) × 6'), T('= 240 + 42 = 282')],
  tip: const T(
    'Este método es la base de casi todos los demás. Conviene practicarlo '
        'hasta que la suma final salga sin esfuerzo.',
    'Almost every other method builds on this one. It is worth practicing until '
        'the final addition comes without effort.',
  ),
  sources: const [
    T('Arthur Benjamin · Secrets of Mental Math, multiplicación básica',
        'Arthur Benjamin · Secrets of Mental Math, basic multiplication'),
  ],
  levels: const [
    T('2 cifras × 1 cifra', '2 digits × 1 digit'),
    T('3 cifras × 1 cifra', '3 digits × 1 digit'),
    T('3 cifras × 6, 7, 8 o 9', '3 digits × 6, 7, 8 or 9'),
  ],
  targetSeconds: const [5, 9, 11],
  generate: (Random r, int level) {
    switch (level) {
      case 1:
        return porPartes(nonRound(r, 12, 99), rint(r, 3, 9));
      case 2:
        return porPartes(nonRound(r, 101, 499), rint(r, 2, 6));
      default:
        return porPartes(nonRound(r, 301, 999), rint(r, 6, 9));
    }
  },
);

// ─── Multiplicar por 11 ─────────────────────────────────────────────────────

Problem porOnce(int n) {
  final d = digitsOf(n);
  final k = d.length;
  final cols = <int>[d[0], for (var i = 1; i < k; i++) d[i - 1] + d[i], d[k - 1]];

  // Carries travel from right to left.
  final out = List<int>.filled(cols.length, 0);
  final notes = <String>[];
  var carry = 0;
  for (var i = cols.length - 1; i >= 0; i--) {
    final v = cols[i] + carry;
    final hadCarry = carry > 0;
    if (i == 0) {
      out[0] = v;
      if (hadCarry) notes.add('${cols[i]} + $carry = $v');
      carry = 0;
    } else {
      out[i] = v % 10;
      final next = v ~/ 10;
      if (hadCarry && next > 0) {
        notes.add(tr('${cols[i]} + $carry = $v, así que escribes ${v % 10} y llevas $next',
            '${cols[i]} + $carry = $v, so write ${v % 10} and carry $next'));
      } else if (hadCarry) {
        notes.add('${cols[i]} + $carry = $v');
      } else if (next > 0) {
        notes.add(tr('de $v escribes ${v % 10} y llevas $next', 'from $v write ${v % 10} and carry $next'));
      }
      carry = next;
    }
  }
  final value = int.parse(out.join());
  final ans = n * 11;
  check(value, ans);

  final gaps = List.filled(k - 1, '_').join(' [|] ');
  final steps = <SolutionStep>[
    SolutionStep(
      tr('Los extremos se quedan: ${d.first} delante y ${d.last} detrás.',
          'The end digits stay: ${d.first} in front and ${d.last} at the end.'),
      '{${d.first}} [|] $gaps [|] {${d.last}}',
    ),
    SolutionStep(
      k == 2
          ? tr('En medio va la suma de las dos cifras.', 'The sum of the two digits goes in the middle.')
          : tr('En medio, la suma de cada pareja de cifras vecinas.',
              'In the middle, the sum of each pair of neighboring digits.'),
      [
        '${cols.first}',
        for (var i = 1; i < cols.length - 1; i++) '{${cols[i]}}',
        '${cols.last}',
      ].join(' [|] '),
    ),
    if (notes.isNotEmpty)
      SolutionStep(
        tr('Resuelve las llevadas de derecha a izquierda: ${notes.join('; ')}.',
            'Resolve the carries from right to left: ${notes.join('; ')}.'),
        out.join(' [|] '),
      ),
    SolutionStep(tr('Resultado.', 'Result.'), '${fmtInt(n)} × 11 = <${fmtInt(ans)}>'),
  ];
  return Problem(
    techniqueId: 'por_once',
    question: '${fmtInt(n)} × 11',
    answer: ans,
    answerText: fmtInt(ans),
    steps: steps,
  );
}

final multiplicarPorOnce = Technique(
  id: 'por_once',
  moduleId: 'atajos',
  symbol: '×11',
  title: const T('Multiplicar por 11', 'Multiplying by 11'),
  tagline: const T('Separa las cifras y escribe su suma en medio.',
      'Split the digits and write their sum in the middle.'),
  intro: const T(
    'Multiplicar por 11 un número de dos cifras es casi inmediato: se separan '
        'las cifras y en el hueco se escribe su suma. Si la suma llega a 10, se '
        'lleva una a la izquierda. El mismo principio sirve para números más '
        'largos.',
    'Multiplying a two-digit number by 11 is almost immediate: split the digits '
        'and write their sum in the gap. If the sum reaches 10, carry one to the '
        'left. The same principle works for longer numbers.',
  ),
  rule: const [
    T('Escribe la primera y la última cifra dejando un hueco entre ellas.',
        'Write the first and last digits with a gap between them.'),
    T('En el hueco, escribe la suma de las dos cifras.', 'In the gap, write the sum of the two digits.'),
    T('Si la suma es 10 o más, deja las unidades y suma 1 a la cifra de la izquierda.',
        'If the sum is 10 or more, keep the units and add 1 to the digit on the left.'),
  ],
  examples: () => [porOnce(43), porOnce(574)],
  why: const T(
    'Multiplicar por 11 es multiplicar por 10 y sumar el propio número. Al '
        'hacer esa suma, la cifra central recoge las dos cifras del número '
        'original.',
    'Multiplying by 11 is multiplying by 10 and adding the number itself. In that '
        'addition, the middle digit collects the two digits of the original number.',
  ),
  whyMath: const [T('43 × 11 = 430 + 43'), T('= 473')],
  tip: const T(
    'Con tres cifras, los extremos se mantienen y en medio van las sumas de '
        'cada pareja de cifras vecinas: 352 × 11 = 3 | 3 + 5 | 5 + 2 | 2 = 3872. '
        'Las llevadas se resuelven de derecha a izquierda.',
    'With three digits, the end digits stay and the middle gets the sum of each '
        'pair of neighbors: 352 × 11 = 3 | 3 + 5 | 5 + 2 | 2 = 3,872. Carries are '
        'resolved from right to left.',
  ),
  sources: const [
    T('Brain Station · How to Calculate Faster than a Calculator #1'),
    T('Matemáticas con Juan · Calcula más rápido que una calculadora'),
    T('Método Trachtenberg · multiplicación por 11', 'Trachtenberg system · multiplying by 11'),
    T('Alexander Bogomolny · Fast Arithmetic Tips (cut-the-knot.org)'),
  ],
  levels: const [
    T('Sin llevadas', 'No carrying'),
    T('Con llevadas', 'With carrying'),
    T('3 cifras', '3 digits'),
  ],
  targetSeconds: const [3, 4, 7],
  generate: (Random r, int level) {
    switch (level) {
      case 1:
        final x = rint(r, 1, 8);
        return porOnce(10 * x + rint(r, 1, 9 - x));
      case 2:
        final x = rint(r, 2, 9);
        return porOnce(10 * x + rint(r, 10 - x, 9));
      default:
        return porOnce(nonRound(r, 101, 999));
    }
  },
);

// ─── Multiplicar por 5, 25 y 50 ─────────────────────────────────────────────

Problem porCinco(int a, int m) {
  assert(m == 5 || m == 25 || m == 50);
  final ans = a * m;
  late final List<SolutionStep> steps;
  final times10 = tr('Multiplica por 10.', 'Multiply by 10.');
  final times100 = tr('Multiplica por 100.', 'Multiply by 100.');
  final half = tr('Divide entre 2.', 'Divide by 2.');
  if (m == 5 && a.isEven) {
    steps = [
      SolutionStep(
        tr('Como ${fmtInt(a)} es par, divide primero entre 2.', 'Since ${fmtInt(a)} is even, divide by 2 first.'),
        '${fmtInt(a)} ÷ 2 = {${fmtInt(a ~/ 2)}}',
      ),
      SolutionStep(times10, '${fmtInt(a ~/ 2)} × 10 = <${fmtInt(ans)}>'),
    ];
    check(a ~/ 2 * 10, ans);
  } else if (m == 5) {
    steps = [
      SolutionStep(times10, '${fmtInt(a)} × 10 = {${fmtInt(a * 10)}}'),
      SolutionStep(half, '${fmtInt(a * 10)} ÷ 2 = <${fmtInt(ans)}>'),
    ];
    check(a * 10 / 2, ans);
  } else if (m == 50) {
    steps = [
      SolutionStep(times100, '${fmtInt(a)} × 100 = {${fmtInt(a * 100)}}'),
      SolutionStep(half, '${fmtInt(a * 100)} ÷ 2 = <${fmtInt(ans)}>'),
    ];
    check(a * 100 / 2, ans);
  } else {
    final halfValue = a * 50;
    steps = [
      SolutionStep(times100, '${fmtInt(a)} × 100 = {${fmtInt(a * 100)}}'),
      SolutionStep(tr('Divide entre 4: primero la mitad…', 'Divide by 4: half first…'),
          '${fmtInt(a * 100)} ÷ 2 = ${fmtInt(halfValue)}'),
      SolutionStep(tr('…y otra vez la mitad.', '…then half again.'), '${fmtInt(halfValue)} ÷ 2 = <${fmtInt(ans)}>'),
    ];
    check(a * 100 / 4, ans);
  }
  return Problem(
    techniqueId: 'por_cinco',
    question: '${fmtInt(a)} × $m',
    answer: ans,
    answerText: fmtInt(ans),
    steps: steps,
  );
}

final multiplicarPorCinco = Technique(
  id: 'por_cinco',
  moduleId: 'atajos',
  symbol: '×5',
  title: const T('Multiplicar por 5, 25 y 50', 'Multiplying by 5, 25 and 50'),
  tagline: const T('Multiplica por 10 o por 100 y divide.', 'Multiply by 10 or 100, then divide.'),
  intro: const T(
    '5, 25 y 50 son fracciones encubiertas de 10 y de 100: 5 es la mitad de '
        '10, 50 es la mitad de 100 y 25 es su cuarta parte. Multiplicar por ellos '
        'se reduce a añadir ceros y dividir entre 2 o entre 4.',
    '5, 25 and 50 are disguised fractions of 10 and 100: 5 is half of 10, 50 is '
        'half of 100 and 25 is a quarter of it. Multiplying by them comes down to '
        'adding zeros and dividing by 2 or 4.',
  ),
  rule: const [
    T('× 5: multiplica por 10 y divide entre 2.', '× 5: multiply by 10 and divide by 2.'),
    T('× 50: multiplica por 100 y divide entre 2.', '× 50: multiply by 100 and divide by 2.'),
    T('× 25: multiplica por 100 y divide entre 4, es decir, calcula la mitad de la mitad.',
        '× 25: multiply by 100 and divide by 4, that is, take half of half.'),
  ],
  examples: () => [porCinco(47, 5), porCinco(47, 25)],
  why: const T(
    'Como 5 = 10 ÷ 2, multiplicar por 5 es lo mismo que multiplicar por 10 y '
        'dividir entre 2. Con 50 = 100 ÷ 2 y 25 = 100 ÷ 4 ocurre lo mismo.',
    'Since 5 = 10 ÷ 2, multiplying by 5 is the same as multiplying by 10 and '
        'dividing by 2. The same holds for 50 = 100 ÷ 2 and 25 = 100 ÷ 4.',
  ),
  whyMath: const [
    T('47 × 5 = 470 ÷ 2 = 235'),
    T('47 × 25 = 4700 ÷ 4 = 1175', '47 × 25 = 4,700 ÷ 4 = 1,175'),
  ],
  tip: const T('Si el número es par, divide primero: 46 × 5 = 23 × 10 = 230.',
      'If the number is even, divide first: 46 × 5 = 23 × 10 = 230.'),
  sources: const [
    T('Alexander Bogomolny · Fast Arithmetic Tips (cut-the-knot.org)'),
    T('Mathnasium · Mental math tricks for multiplying by 5, 9, 11 and 25'),
  ],
  levels: const [T('× 5'), T('× 5 y × 50', '× 5 and × 50'), T('× 25')],
  targetSeconds: const [4, 5, 7],
  generate: (Random r, int level) {
    switch (level) {
      case 1:
        return porCinco(nonRound(r, 12, 99), 5);
      case 2:
        return chance(r, 0.5) ? porCinco(nonRound(r, 12, 99), 50) : porCinco(nonRound(r, 102, 998), 5);
      default:
        return chance(r, 0.7) ? porCinco(nonRound(r, 12, 99), 25) : porCinco(4 * rint(r, 26, 249), 25);
    }
  },
);

// ─── Multiplicar por 9 y por 99 ─────────────────────────────────────────────

Problem porNueve(int a, int m) {
  assert(m == 9 || m == 99 || m == 999);
  final p = m + 1;
  final big = a * p;
  final ans = a * m;
  check(big - a, ans);
  return Problem(
    techniqueId: 'por_nueve',
    question: '${fmtInt(a)} × $m',
    answer: ans,
    answerText: fmtInt(ans),
    steps: [
      SolutionStep(
        tr('$m es ${fmtInt(p)} − 1: multiplica por ${fmtInt(p)}.', '$m is ${fmtInt(p)} − 1: multiply by ${fmtInt(p)}.'),
        '${fmtInt(a)} × ${fmtInt(p)} = {${fmtInt(big)}}',
      ),
      SolutionStep(
        tr('Resta el número original.', 'Subtract the original number.'),
        '${fmtInt(big)} − {${fmtInt(a)}} = <${fmtInt(ans)}>',
      ),
    ],
  );
}

final multiplicarPorNueve = Technique(
  id: 'por_nueve',
  moduleId: 'atajos',
  symbol: '×9',
  title: const T('Multiplicar por 9 y por 99', 'Multiplying by 9 and 99'),
  tagline: const T('Multiplica por 10 o por 100 y resta el número.',
      'Multiply by 10 or 100, then subtract the number.'),
  intro: const T(
    '9 es 10 menos 1, y 99 es 100 menos 1. Por eso, para multiplicar por 9 '
        'basta con añadir un cero y restar el número original. Para multiplicar '
        'por 99 se añaden dos ceros, y para 999, tres.',
    '9 is 10 minus 1, and 99 is 100 minus 1. So to multiply by 9 you add a zero '
        'and subtract the original number. To multiply by 99 you add two zeros, and '
        'for 999, three.',
  ),
  rule: const [
    T('× 9: añade un cero y resta el número.', '× 9: add a zero and subtract the number.'),
    T('× 99: añade dos ceros y resta el número.', '× 99: add two zeros and subtract the number.'),
    T('× 999: añade tres ceros y resta el número.', '× 999: add three zeros and subtract the number.'),
  ],
  examples: () => [porNueve(47, 9), porNueve(36, 99)],
  why: const T(
    'Es la propiedad distributiva aplicada a una resta: multiplicar por '
        '10 − 1 es multiplicar por 10 y quitar una vez el número.',
    'This is the distributive property applied to a subtraction: multiplying by '
        '10 − 1 means multiplying by 10 and taking the number away once.',
  ),
  whyMath: const [T('47 × 9 = 47 × (10 − 1)'), T('= 470 − 47 = 423')],
  tip: const T(
    'En la tabla del 9, las decenas suben de una en una y las unidades bajan: '
        '09, 18, 27, 36… Además, las dos cifras de cada resultado suman 9.',
    'In the 9 times table, the tens go up by one and the units go down: 09, 18, '
        '27, 36… And the two digits of each result add up to 9.',
  ),
  sources: const [
    T('Alexander Bogomolny · Fast Arithmetic Tips (cut-the-knot.org)'),
    T('Brain Station · How to Calculate Faster than a Calculator #2 (la tabla del 9)',
        'Brain Station · How to Calculate Faster than a Calculator #2 (the 9 times table)'),
  ],
  levels: const [T('× 9'), T('× 99'), T('× 999 y 3 cifras × 99', '× 999 and 3 digits × 99')],
  targetSeconds: const [4, 6, 8],
  generate: (Random r, int level) {
    switch (level) {
      case 1:
        return porNueve(nonRound(r, 12, 99), 9);
      case 2:
        return porNueve(nonRound(r, 12, 99), 99);
      default:
        return chance(r, 0.5) ? porNueve(nonRound(r, 12, 99), 999) : porNueve(nonRound(r, 101, 999), 99);
    }
  },
);
