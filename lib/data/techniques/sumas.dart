import 'dart:math';

import '../../core/format.dart';
import '../../l10n/lang.dart';
import '../models.dart';
import 'util.dart';

// ─── Sumar de izquierda a derecha ───────────────────────────────────────────

String _placeName(int part) {
  if (part >= 1000) return tr('los millares', 'the thousands');
  if (part >= 100) return tr('las centenas', 'the hundreds');
  if (part >= 10) return tr('las decenas', 'the tens');
  return tr('las unidades', 'the units');
}

Problem sumaIzq(int a, int b) {
  final parts = placeParts(b);
  final steps = <SolutionStep>[
    if (parts.length > 1)
      SolutionStep(
        tr('Descompón ${fmtInt(b)} según el valor de sus cifras.', 'Break ${fmtInt(b)} into place values.'),
        '${fmtInt(b)} = ${parts.map((p) => '{${fmtInt(p)}}').join(' + ')}',
      ),
  ];
  var acc = a;
  for (var i = 0; i < parts.length; i++) {
    final p = parts[i];
    final next = acc + p;
    final last = i == parts.length - 1;
    steps.add(SolutionStep(
      tr('Suma ${_placeName(p)}.', 'Add ${_placeName(p)}.'),
      '${fmtInt(acc)} + {${fmtInt(p)}} = ${last ? '<${fmtInt(next)}>' : fmtInt(next)}',
    ));
    acc = next;
  }
  check(acc, a + b);
  return Problem(
    techniqueId: 'suma_izq',
    question: '${fmtInt(a)} + ${fmtInt(b)}',
    answer: a + b,
    answerText: fmtInt(a + b),
    steps: steps,
  );
}

final sumaIzquierda = Technique(
  id: 'suma_izq',
  moduleId: 'sumas',
  symbol: '+',
  title: const T('Sumar de izquierda a derecha', 'Adding from left to right'),
  tagline: const T('Primero las cifras grandes, después las pequeñas.', 'Big digits first, small ones after.'),
  intro: const T(
    'En papel sumamos de derecha a izquierda, pero de cabeza conviene hacerlo '
        'al revés. Si empiezas por las cifras de mayor valor, cada paso deja un '
        'problema más sencillo y la respuesta aparece en el mismo orden en que se '
        'dice en voz alta.',
    'On paper we add from right to left, but in your head it pays to work the '
        'other way round. Starting with the largest place value leaves a simpler '
        'problem after each step, and the answer comes out in the order you would '
        'say it aloud.',
  ),
  rule: const [
    T('Descompón el segundo número en centenas, decenas y unidades.',
        'Break the second number into hundreds, tens and units.'),
    T('Suma esas partes al primero, de la mayor a la menor.',
        'Add those parts to the first number, largest first.'),
    T('Quédate solo con el resultado parcial: cada paso sustituye al anterior.',
        'Keep only the running total: each step replaces the one before.'),
  ],
  examples: () => [sumaIzq(48, 37), sumaIzq(314, 159)],
  why: const T(
    'Sumar 37 es lo mismo que sumar 30 y después 7. Al empezar por la parte '
        'mayor, las primeras cifras del resultado quedan fijadas enseguida y la '
        'memoria solo tiene que retener un número cada vez.',
    'Adding 37 is the same as adding 30 and then 7. Starting with the larger part '
        'fixes the first digits of the answer early, so you only have to hold one '
        'number in mind at a time.',
  ),
  whyMath: const [T('48 + 37 = (48 + 30) + 7'), T('= 78 + 7 = 85')],
  tip: const T(
    'Con números de tres cifras, repetir el problema en voz baja ayuda a no '
        'perderlo mientras calculas.',
    'With three-digit numbers, repeating the problem under your breath helps you '
        'keep hold of it while you work.',
  ),
  sources: const [
    T('Arthur Benjamin · Secrets of Mental Math (The Great Courses), sumas y restas',
        'Arthur Benjamin · Secrets of Mental Math (The Great Courses), addition and subtraction'),
  ],
  levels: const [
    T('2 cifras + 2 cifras', '2 digits + 2 digits'),
    T('3 cifras + 2 cifras', '3 digits + 2 digits'),
    T('3 cifras + 3 cifras', '3 digits + 3 digits'),
  ],
  targetSeconds: const [5, 7, 10],
  generate: (Random r, int level) {
    switch (level) {
      case 1:
        return sumaIzq(nonRound(r, 21, 89), nonRound(r, 12, 89));
      case 2:
        return sumaIzq(nonRound(r, 101, 899), nonRound(r, 12, 98));
      default:
        int b;
        do {
          b = nonRound(r, 112, 899);
        } while ((b ~/ 10) % 10 == 0);
        return sumaIzq(nonRound(r, 101, 899), b);
    }
  },
);

// ─── Redondear y compensar ──────────────────────────────────────────────────

Problem redondeo(int near, int round, int other, {bool nearFirst = true}) {
  final d = round - near;
  final s = round + other;
  final ans = near + other;
  check(s - d, ans);
  final question = nearFirst
      ? '${fmtInt(near)} + ${fmtInt(other)}'
      : '${fmtInt(other)} + ${fmtInt(near)}';
  return Problem(
    techniqueId: 'redondeo',
    question: question,
    answer: ans,
    answerText: fmtInt(ans),
    steps: [
      SolutionStep(
        tr('${fmtInt(near)} está a $d de ${fmtInt(round)}.', '${fmtInt(near)} is $d away from ${fmtInt(round)}.'),
        '${fmtInt(near)} = {${fmtInt(round)}} − $d',
      ),
      SolutionStep(
        tr('Suma el número redondo.', 'Add the round number.'),
        '{${fmtInt(round)}} + ${fmtInt(other)} = ${fmtInt(s)}',
      ),
      SolutionStep(
        d == 1
            ? tr('Quita la unidad que añadiste al redondear.', 'Take away the 1 you added when rounding.')
            : tr('Quita las $d unidades que añadiste al redondear.', 'Take away the $d you added when rounding.'),
        '${fmtInt(s)} − {$d} = <${fmtInt(ans)}>',
      ),
    ],
  );
}

final redondear = Technique(
  id: 'redondeo',
  moduleId: 'sumas',
  symbol: '≈',
  title: const T('Redondear y compensar', 'Rounding and compensating'),
  tagline: const T('Suma un número redondo y corrige al final.', 'Add a round number, then correct.'),
  intro: const T(
    'Cuando uno de los sumandos está a pocas unidades de una decena, una '
        'centena o un millar, es más cómodo sumar el número redondo y corregir '
        'después. 497 + 368 exige varias llevadas; 500 + 368 se resuelve al '
        'instante.',
    'When one of the numbers is a few units away from a ten, a hundred or a '
        'thousand, it is easier to add the round number and correct afterwards. '
        '497 + 368 needs several carries; 500 + 368 is immediate.',
  ),
  rule: const [
    T('Busca el sumando que esté más cerca de un número redondo.',
        'Find the number that is closest to a round number.'),
    T('Suma el número redondo en su lugar.', 'Add the round number instead.'),
    T('Resta lo que añadiste al redondear.', 'Take away what you added when rounding.'),
  ],
  examples: () => [redondeo(77, 80, 64), redondeo(497, 500, 368)],
  why: const T(
    'Como 497 = 500 − 3, sumar 497 equivale a sumar 500 y quitar 3. La '
        'cantidad total es la misma; solo cambia el orden de las operaciones.',
    'Since 497 = 500 − 3, adding 497 is the same as adding 500 and taking away 3. '
        'The total does not change; only the order of the operations does.',
  ),
  whyMath: const [T('497 + 368 = 500 + 368 − 3'), T('= 868 − 3 = 865')],
  tip: const T(
    'También funciona hacia abajo: 503 + 268 = 500 + 268 + 3. Redondea '
        'siempre al número redondo más próximo.',
    'It works downwards too: 503 + 268 = 500 + 268 + 3. Always round to the '
        'nearest round number.',
  ),
  sources: const [
    T('Brain Station · How to Calculate Faster than a Calculator #2'),
    T('Matemáticas con Juan · Sumas y restas. Cálculo mental'),
  ],
  levels: const [
    T('2 cifras', '2 digits'),
    T('Cerca de una centena', 'Near a hundred'),
    T('Cerca de un millar', 'Near a thousand'),
  ],
  targetSeconds: const [5, 7, 9],
  generate: (Random r, int level) {
    final nearFirst = chance(r, 0.5);
    switch (level) {
      case 1:
        final t = rint(r, 1, 8);
        final near = 10 * t + rint(r, 7, 9);
        return redondeo(near, 10 * (t + 1), nonRound(r, 12, 89), nearFirst: nearFirst);
      case 2:
        final h = rint(r, 2, 9);
        return redondeo(100 * h - rint(r, 1, 4), 100 * h, nonRound(r, 101, 899), nearFirst: nearFirst);
      default:
        final k = rint(r, 2, 8);
        return redondeo(1000 * k - rint(r, 1, 9), 1000 * k, nonRound(r, 1001, 8999),
            nearFirst: nearFirst);
    }
  },
);

// ─── Restar compensando ─────────────────────────────────────────────────────

Problem restaComp(int a, int b, int round) {
  final d = round - b;
  final x = a - round;
  final ans = a - b;
  check(x + d, ans);
  check((a + d) - round, ans);
  return Problem(
    techniqueId: 'resta_comp',
    question: '${fmtInt(a)} − ${fmtInt(b)}',
    answer: ans,
    answerText: fmtInt(ans),
    steps: [
      SolutionStep(
        tr('${fmtInt(b)} está a $d de ${fmtInt(round)}.', '${fmtInt(b)} is $d away from ${fmtInt(round)}.'),
        '${fmtInt(b)} = {${fmtInt(round)}} − $d',
      ),
      SolutionStep(
        tr('Resta el número redondo.', 'Subtract the round number.'),
        '${fmtInt(a)} − {${fmtInt(round)}} = ${fmtInt(x)}',
      ),
      SolutionStep(
        tr('Devuelve lo que has restado de más.', 'Give back what you subtracted in excess.'),
        '${fmtInt(x)} + {$d} = <${fmtInt(ans)}>',
      ),
      SolutionStep(
        tr('Otra forma: suma $d a los dos números; la diferencia no cambia.',
            'Another way: add $d to both numbers; the difference stays the same.'),
        '${fmtInt(a + d)} − ${fmtInt(round)} = <${fmtInt(ans)}>',
      ),
    ],
  );
}

final restarCompensando = Technique(
  id: 'resta_comp',
  moduleId: 'sumas',
  symbol: '−',
  title: const T('Restar compensando', 'Subtracting by compensation'),
  tagline: const T('Resta de más y devuelve la diferencia.', 'Subtract too much, then give it back.'),
  intro: const T(
    'Restar 29 obliga a pedir prestado; restar 30, no. La idea es restar un '
        'número redondo y devolver después lo que se ha quitado de más. Así '
        'desaparecen las llevadas en la mayoría de las restas.',
    "Subtracting 29 means borrowing; subtracting 30 doesn't. The idea is to "
        'subtract a round number and then give back what you took away in excess. '
        'That removes the borrowing from most subtractions.',
  ),
  rule: const [
    T('Redondea hacia arriba el número que restas.', 'Round the number you subtract up.'),
    T('Resta el número redondo.', 'Subtract the round number.'),
    T('Suma la diferencia que habías restado de más.', 'Add back the difference you subtracted in excess.'),
  ],
  examples: () => [restaComp(74, 29, 30), restaComp(835, 497, 500)],
  why: const T(
    'Restar 29 es restar 30 y sumar 1. Hay una segunda forma de verlo: si '
        'sumas lo mismo a los dos números, la diferencia entre ellos no cambia, '
        'así que 74 − 29 = 75 − 30.',
    'Subtracting 29 is subtracting 30 and adding 1. There is a second way to see '
        'it: if you add the same amount to both numbers, the difference between '
        'them stays the same, so 74 − 29 = 75 − 30.',
  ),
  whyMath: const [T('74 − 29 = 74 − 30 + 1 = 45'), T('74 − 29 = 75 − 30 = 45')],
  tip: const T(
    'Las dos variantes son igual de válidas. Con la práctica elegirás sin '
        'pensar la que te resulte más cómoda en cada caso.',
    'Both versions are equally valid. With practice you will pick the more '
        'convenient one without thinking.',
  ),
  sources: const [
    T('Arthur Benjamin · Secrets of Mental Math'),
    T('Matemáticas con Juan · Sumas y restas. Cálculo mental'),
    T('Akash Vukoti · Easy Subtraction Trick'),
  ],
  levels: const [
    T('2 cifras', '2 digits'),
    T('3 cifras − 2 cifras', '3 digits − 2 digits'),
    T('Cerca de una centena', 'Near a hundred'),
  ],
  targetSeconds: const [5, 6, 8],
  generate: (Random r, int level) {
    switch (level) {
      case 1:
        final t = rint(r, 1, 7);
        final u = rint(r, 6, 9);
        final b = 10 * t + u;
        int a;
        do {
          a = rint(r, b + 5, 99);
        } while (a % 10 >= u);
        return restaComp(a, b, 10 * (t + 1));
      case 2:
        final t = rint(r, 1, 9);
        final u = rint(r, 6, 9);
        final b = 10 * t + u;
        int a;
        do {
          a = rint(r, 110, 999);
        } while (a % 10 >= u);
        return restaComp(a, b, 10 * (t + 1));
      default:
        final h = rint(r, 2, 8);
        final b = 100 * h - rint(r, 1, 4);
        int a;
        do {
          a = rint(r, b + 20, 999);
        } while (a % 100 >= b % 100);
        return restaComp(a, b, 100 * h);
    }
  },
);

// ─── Complementos a 100 y a 1000 ────────────────────────────────────────────

Problem complemento(int n, int base) {
  final k = base.toString().length - 1;
  final digits = n.toString().padLeft(k, '0').split('').map(int.parse).toList();
  final ans = base - n;
  var lastNonZero = digits.length - 1;
  while (lastNonZero > 0 && digits[lastNonZero] == 0) {
    lastNonZero--;
  }
  final comp = <int>[
    for (var i = 0; i < digits.length; i++)
      if (i < lastNonZero)
        9 - digits[i]
      else if (i == lastNonZero)
        10 - digits[i]
      else
        0,
  ];
  check(int.parse(comp.join()), ans);
  final trailingZeros = lastNonZero < digits.length - 1;
  final steps = <SolutionStep>[
    if (lastNonZero > 0)
      SolutionStep(
        lastNonZero == 1
            ? tr('La primera cifra se completa hasta 9.', 'The first digit goes up to 9.')
            : tr('Las primeras cifras se completan hasta 9.', 'The first digits go up to 9.'),
        [for (var i = 0; i < lastNonZero; i++) '${digits[i]} + {${comp[i]}} = 9'].join('   '),
      ),
    SolutionStep(
      trailingZeros
          ? tr('La última cifra distinta de cero se completa hasta 10.', 'The last non-zero digit goes up to 10.')
          : tr('La última cifra se completa hasta 10.', 'The last digit goes up to 10.'),
      '${digits[lastNonZero]} + {${comp[lastNonZero]}} = 10',
    ),
    if (trailingZeros) SolutionStep(tr('Los ceros finales se mantienen.', 'The trailing zeros stay as they are.')),
    SolutionStep(tr('Resultado.', 'Result.'), '${fmtInt(base)} − ${fmtInt(n)} = <${fmtInt(ans)}>'),
  ];
  return Problem(
    techniqueId: 'complementos',
    question: '${fmtInt(base)} − ${fmtInt(n)}',
    answer: ans,
    answerText: fmtInt(ans),
    steps: steps,
  );
}

Problem cambio(int priceCents, int pay) {
  final euros = priceCents ~/ 100;
  final cents = priceCents % 100;
  final backEuros = pay - 1 - euros;
  final backCents = 100 - cents;
  final ansCents = pay * 100 - priceCents;
  check(backEuros * 100 + backCents, ansCents);
  return Problem(
    techniqueId: 'complementos',
    question: '${fmtEuro(pay)} − ${fmtMoney(priceCents)}',
    prompt: tr('Pagas con ${fmtEuro(pay)}. ¿Cuánto te devuelven?',
        'You pay with a ${fmtEuro(pay)} note. How much change do you get?'),
    answer: normalize(ansCents / 100),
    answerText: fmtMoney(ansCents),
    decimalInput: true,
    suffix: '€',
    steps: [
      SolutionStep(
        tr('Los euros se completan hasta ${pay - 1}.', 'The euros go up to ${pay - 1}.'),
        '$euros + {$backEuros} = ${pay - 1}',
      ),
      SolutionStep(
        tr('Los céntimos se completan hasta 100.', 'The cents go up to 100.'),
        '$cents + {$backCents} = 100',
      ),
      SolutionStep(tr('Junta euros y céntimos.', 'Put euros and cents together.'), '<${fmtMoney(ansCents)}>'),
    ],
  );
}

final complementos = Technique(
  id: 'complementos',
  moduleId: 'sumas',
  symbol: '100',
  title: const T('Complementos a 100 y a 1000', 'Complements to 100 and 1000'),
  tagline: const T('Cada cifra hasta 9 y la última hasta 10.', 'Every digit up to 9, the last one up to 10.'),
  intro: const T(
    'El complemento de un número es lo que le falta para llegar a 100, a 1000 '
        'o a la siguiente potencia de 10. Se calcula de izquierda a derecha y sin '
        'llevadas, y aparece a todas horas: al dar el cambio, al restar o al '
        'comparar cantidades.',
    'The complement of a number is what it needs to reach 100, 1000 or the next '
        'power of 10. You find it from left to right with no carrying, and it comes '
        'up all the time: giving change, subtracting, comparing amounts.',
  ),
  rule: const [
    T('Completa cada cifra hasta 9, de izquierda a derecha.', 'Take each digit up to 9, from left to right.'),
    T('Completa la última cifra hasta 10.', 'Take the last digit up to 10.'),
    T('Si el número acaba en cero, los ceros se mantienen y es la última cifra '
        'distinta de cero la que se completa hasta 10.',
        'If the number ends in zero, the zeros stay and the last non-zero digit '
        'goes up to 10.'),
  ],
  examples: () => [complemento(675, 1000), cambio(1357, 20)],
  why: const T(
    'Al sumar un número y su complemento, la columna de las unidades da 10 y '
        'cada una de las demás da 9 más la llevada, es decir, también 10. Por eso '
        '675 + 325 = 1000.',
    'When you add a number and its complement, the units column makes 10 and '
        'every other column makes 9 plus the carry, which is also 10. That is why '
        '675 + 325 = 1000.',
  ),
  whyMath: const [T('5 + 5 = 10'), T('7 + 2 + 1 = 10'), T('6 + 3 + 1 = 10')],
  tip: const T(
    'Para dar el cambio de un billete de 20 €, los euros se completan hasta 19 '
        'y los céntimos hasta 100: si algo cuesta 13,57 €, el cambio es 6,43 €.',
    'For change from a €20 note, the euros go up to 19 and the cents up to 100: '
        'if something costs €13.57, the change is €6.43.',
  ),
  sources: const [
    T('Arthur Benjamin · Secrets of Mental Math'),
    T('Matemáticas védicas · «Todos desde 9 y el último desde 10»',
        'Vedic mathematics · "All from 9 and the last from 10"'),
  ],
  levels: const [
    T('Hasta 100', 'Up to 100'),
    T('Hasta 1000', 'Up to 1000'),
    T('El cambio', 'Giving change'),
  ],
  targetSeconds: const [3, 5, 7],
  generate: (Random r, int level) {
    switch (level) {
      case 1:
        return complemento(chance(r, 0.85) ? nonRound(r, 11, 99) : 10 * rint(r, 1, 9), 100);
      case 2:
        return complemento(chance(r, 0.85) ? nonRound(r, 101, 999) : 10 * rint(r, 11, 99), 1000);
      default:
        final pay = pick(r, const [10, 20, 20, 50]);
        int price;
        do {
          price = rint(r, 101, pay * 100 - 1);
        } while (price % 100 == 0);
        return cambio(price, pay);
    }
  },
);

// ─── Restar con complementos ────────────────────────────────────────────────

Problem restaComplementos(int a, int b) {
  final round = (b ~/ 100 + 1) * 100;
  final c = round - b;
  final x = a - round;
  final ans = a - b;
  check(x + c, ans);
  return Problem(
    techniqueId: 'resta_complementos',
    question: '${fmtInt(a)} − ${fmtInt(b)}',
    answer: ans,
    answerText: fmtInt(ans),
    steps: [
      SolutionStep(
        tr('Sube ${fmtInt(b)} hasta ${fmtInt(round)}: le faltan $c.',
            'Take ${fmtInt(b)} up to ${fmtInt(round)}: it needs $c.'),
        '${fmtInt(b)} + {$c} = ${fmtInt(round)}',
      ),
      SolutionStep(
        tr('Resta la centena completa.', 'Subtract the full hundred.'),
        '${fmtInt(a)} − {${fmtInt(round)}} = ${fmtInt(x)}',
      ),
      SolutionStep(
        tr('Suma el complemento.', 'Add the complement.'),
        '${fmtInt(x)} + {$c} = <${fmtInt(ans)}>',
      ),
    ],
  );
}

/// [a] − [b] where the last two digits of [b] exceed those of [a].
Problem _borrowingPair(Random r, int aMin, int aMax, int bMin, int bMax) {
  while (true) {
    final b = nonRound(r, bMin, bMax);
    if (b % 100 < 11) continue;
    for (var tries = 0; tries < 60; tries++) {
      final a = rint(r, aMin, aMax);
      if (a > b + 20 && a % 100 < b % 100) return restaComplementos(a, b);
    }
  }
}

final restarConComplementos = Technique(
  id: 'resta_complementos',
  moduleId: 'sumas',
  symbol: '±',
  title: const T('Restar con complementos', 'Subtracting with complements'),
  tagline: const T('Resta la centena siguiente y suma lo que falta.',
      'Subtract the next hundred, then add what was missing.'),
  intro: const T(
    'La mayoría de las restas de tres cifras obligan a pedir prestado. Para '
        'evitarlo, se resta la centena inmediatamente superior y se suma el '
        'complemento. La resta difícil se convierte en una resta de centenas y '
        'una suma sin llevadas.',
    'Most three-digit subtractions involve borrowing. To avoid it, subtract the '
        'next hundred up and then add the complement. The hard subtraction becomes '
        'a subtraction of hundreds and an addition with no carrying.',
  ),
  rule: const [
    T('Redondea el número que restas hasta la centena siguiente.',
        'Round the number you subtract up to the next hundred.'),
    T('Resta esa centena.', 'Subtract that hundred.'),
    T('Suma lo que le faltaba al número para llegar a ella: su complemento.',
        'Add what the number needed to reach it: its complement.'),
  ],
  examples: () => [restaComplementos(835, 467), restaComplementos(1234, 567)],
  why: const T(
    'Como 467 = 500 − 33, restar 467 equivale a restar 500 y sumar 33. El '
        'complemento de 67 hasta 100 se obtiene con la regla de la lección '
        'anterior.',
    'Since 467 = 500 − 33, subtracting 467 is the same as subtracting 500 and '
        'adding 33. The complement of 67 to 100 comes from the rule in the previous '
        'lesson.',
  ),
  whyMath: const [T('835 − 467 = 835 − 500 + 33'), T('= 335 + 33 = 368')],
  tip: const T(
    'Es la misma idea que restar compensando, llevada a las centenas. Resulta '
        'especialmente útil cuando las dos últimas cifras del número que restas '
        'son mayores que las del otro.',
    'This is the same idea as subtracting by compensation, taken to the hundreds. '
        'It helps most when the last two digits of the number you subtract are '
        'larger than those of the other number.',
  ),
  sources: const [T('Arthur Benjamin · Secrets of Mental Math')],
  levels: const [
    T('3 cifras − 2 cifras', '3 digits − 2 digits'),
    T('3 cifras − 3 cifras', '3 digits − 3 digits'),
    T('4 cifras − 3 cifras', '4 digits − 3 digits'),
  ],
  targetSeconds: const [6, 8, 10],
  generate: (Random r, int level) {
    switch (level) {
      case 1:
        return _borrowingPair(r, 120, 999, 12, 99);
      case 2:
        return _borrowingPair(r, 150, 999, 112, 899);
      default:
        return _borrowingPair(r, 1100, 9999, 112, 999);
    }
  },
);
