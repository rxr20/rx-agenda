/// Grading + Diamond reward rules. Pure config: edit here, not in UI.
class GradeRule {
  const GradeRule(this.minScore, this.grade, this.diamonds);
  final int minScore;
  final String grade;
  final int diamonds;
}

const gradeRules = [
  GradeRule(90, 'A+', 120),
  GradeRule(80, 'A', 100),
  GradeRule(70, 'B', 75),
  GradeRule(60, 'C', 50),
  GradeRule(40, 'D', 30),
  GradeRule(20, 'E', 15),
  GradeRule(0, 'F', 5),
];

GradeRule gradeRuleFor(int score) => gradeRules.firstWhere((r) => score >= r.minScore);

/// A day counts toward the day-streak when its score is at least this (grade C).
const goodDayMinScore = 60;

const perfectDayBonus = 20;

/// Exact day-streak lengths that pay a one-time bonus when a day is closed.
const streakBonuses = {7: 50, 30: 150, 100: 400};

String encouragement(String? grade) {
  switch (grade) {
    case 'A+':
    case 'A':
    case 'B':
      return 'Nice work. See you tomorrow.';
    case 'C':
    case 'D':
      return 'Solid effort. See you tomorrow.';
    default:
      return 'Every page counts. A fresh one awaits tomorrow.';
  }
}
