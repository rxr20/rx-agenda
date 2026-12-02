import 'dart:math';

final _rng = Random();

String newId() =>
    '${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}${_rng.nextInt(46656).toRadixString(36)}';

/// Stable across runs (unlike String.hashCode). Used for deterministic shop generation.
int stableHash(String s) {
  var h = 7;
  for (final c in s.codeUnits) {
    h = (h * 31 + c) & 0x7fffffff;
  }
  return h;
}
