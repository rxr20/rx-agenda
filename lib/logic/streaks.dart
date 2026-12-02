class Streak {
  const Streak(this.current, this.best);
  final int current;
  final int best;
}

/// [seq] is chronological: true = success, false = failure, null = neutral (nothing scheduled
/// or still pending). Neutral days neither extend nor break a streak.
Streak computeStreak(List<bool?> seq) {
  var best = 0;
  var run = 0;
  for (final v in seq) {
    if (v == true) {
      run++;
      if (run > best) best = run;
    } else if (v == false) {
      run = 0;
    }
  }
  var cur = 0;
  for (var i = seq.length - 1; i >= 0; i--) {
    final v = seq[i];
    if (v == null) continue;
    if (v) {
      cur++;
    } else {
      break;
    }
  }
  return Streak(cur, best);
}
