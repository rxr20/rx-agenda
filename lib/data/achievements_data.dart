/// Achievement definitions. A level is reached when the metric >= thresholds[level-1].
/// Metrics are computed in logic/achievement_metrics.dart (keys must match).
class AchievementDef {
  const AchievementDef(this.id, this.name, this.emoji, this.category, this.description, this.metric, this.thresholds);
  final String id;
  final String name;
  final String emoji;
  final String category;
  final String description; // short, describes what progress counts
  final String metric;
  final List<int> thresholds; // bronze, silver, gold, diamond
}

const achievementCategories = [
  'General', 'Morning', 'Health', 'Work', 'Personal', 'Evening', 'Habits',
  'Tasks', 'Journal', 'Dreams', 'Diary', 'Garden', 'Economy',
];

const levelNames = ['Locked', 'Bronze', 'Silver', 'Gold', 'Diamond'];

const achievementDefs = <AchievementDef>[
  AchievementDef('first_step', 'First Step', '🌱', 'General', 'Habits completed', 'habitCompletions', [1, 25, 100, 500]),
  AchievementDef('on_fire', 'On Fire', '🔥', 'General', 'Best day streak', 'bestStreak', [3, 7, 30, 100]),
  AchievementDef('diamond_routine', 'Diamond Routine', '💎', 'General', 'Days closed', 'closedDays', [1, 7, 30, 100]),
  AchievementDef('straight_a', 'Straight A', '🅰️', 'General', 'Days graded A or better', 'aDays', [1, 10, 50, 200]),
  AchievementDef('perfect_week', 'Perfect Week', '🌈', 'General', 'Longest run of perfect days', 'perfectRun', [3, 5, 7, 14]),
  AchievementDef('perfect_month', 'Perfect Month', '🏆', 'General', 'Longest run of perfect days', 'perfectRun', [10, 20, 30, 60]),
  AchievementDef('morning_riser', 'Morning Riser', '🌅', 'Morning', 'Morning habits completed', 'routine:morning', [10, 50, 200, 500]),
  AchievementDef('sunrise_master', 'Sunrise Master', '☀️', 'Morning', 'Best Morning routine streak', 'routineStreak:morning', [3, 7, 30, 100]),
  AchievementDef('getting_stronger', 'Getting Stronger', '💪', 'Health', 'Health habits completed', 'routine:health', [10, 50, 200, 500]),
  AchievementDef('iron_routine', 'Iron Routine', '🏋️', 'Health', 'Best Health routine streak', 'routineStreak:health', [3, 7, 30, 100]),
  AchievementDef('work_horse', 'Work Horse', '💼', 'Work', 'Work habits completed', 'routine:work', [10, 50, 200, 500]),
  AchievementDef('deadline_slayer', 'Deadline Slayer', '🎯', 'Work', 'Tasks finished by their due date', 'tasksOnTime', [1, 10, 50, 200]),
  AchievementDef('big_heart', 'Big Heart', '❤️', 'Personal', 'Personal habits completed', 'routine:personal', [10, 50, 200, 500]),
  AchievementDef('inner_peace', 'Inner Peace', '🧘', 'Personal', 'Best Personal routine streak', 'routineStreak:personal', [3, 7, 30, 100]),
  AchievementDef('night_owl', 'Night Owl', '🦉', 'Evening', 'Evening habits completed', 'routine:evening', [10, 50, 200, 500]),
  AchievementDef('sweet_dreams', 'Sweet Dreams', '😴', 'Evening', 'Best Evening routine streak', 'routineStreak:evening', [3, 7, 30, 100]),
  AchievementDef('habit_collector', 'Habit Collector', '📚', 'Habits', 'Habits created', 'habitCount', [1, 5, 10, 20]),
  AchievementDef('task_master', 'Task Master', '✅', 'Tasks', 'Tasks completed', 'tasksCompleted', [1, 25, 100, 500]),
  AchievementDef('chronicler', 'Chronicler', '📝', 'Journal', 'Notes written', 'notes', [1, 10, 50, 200]),
  AchievementDef('dream_keeper', 'Dream Keeper', '🌙', 'Dreams', 'Dreams recorded', 'dreams', [1, 10, 30, 100]),
  AchievementDef('dear_diary', 'Dear Diary', '📔', 'Diary', 'Diary entries written', 'diary', [1, 7, 30, 100]),
  AchievementDef('garden_keeper', 'Garden Keeper', '🌳', 'Garden', 'Objects placed in the garden', 'placedItems', [1, 10, 50, 200]),
  AchievementDef('little_world', 'Little World', '🏡', 'Garden', 'Garden + inventory value (💎)', 'gardenValue', [100, 1000, 5000, 20000]),
  AchievementDef('market_maker', 'Market Maker', '🛒', 'Economy', 'Shop purchases', 'purchases', [1, 10, 50, 200]),
  AchievementDef('diamond_hoard', 'Diamond Hoard', '💰', 'Economy', 'Diamonds earned (lifetime)', 'diamondsEarned', [100, 1000, 5000, 25000]),
];
