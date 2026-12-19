import 'dart:math';

int rint(Random r, int min, int max) => min + r.nextInt(max - min + 1);

T pick<T>(Random r, List<T> xs) => xs[r.nextInt(xs.length)];

bool chance(Random r, double p) => r.nextDouble() < p;

/// Random integer in [min, max] that is not a multiple of 10.
int nonRound(Random r, int min, int max) {
  int v;
  do {
    v = rint(r, min, max);
  } while (v % 10 == 0);
  return v;
}

/// Guards every worked solution: the value reached by the mental method must
/// match the direct computation. Runs in debug builds and in tests.
void check(num method, num direct) {
  assert(
    (method - direct).abs() < 1e-9,
    'The method gives $method but the answer is $direct',
  );
}

/// Splits [n] into its non-zero place values: 326 → [300, 20, 6].
List<int> placeParts(int n) {
  final parts = <int>[];
  var place = 1;
  var x = n;
  while (x > 0) {
    final d = x % 10;
    if (d != 0) parts.add(d * place);
    x ~/= 10;
    place *= 10;
  }
  return parts.reversed.toList();
}

List<int> digitsOf(int n) =>
    n.toString().split('').map(int.parse).toList(growable: false);

int digitSum(Iterable<int> digits) => digits.fold(0, (a, b) => a + b);
