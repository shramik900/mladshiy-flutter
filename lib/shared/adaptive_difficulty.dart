import 'package:shared_preferences/shared_preferences.dart';

class AdaptiveDifficultyState {
  const AdaptiveDifficultyState({this.level = 1, this.correctStreak = 0, this.wrongStreak = 0});
  final int level;
  final int correctStreak;
  final int wrongStreak;
}

class AdaptiveDifficulty {
  static const minLevel = 1;
  static const maxLevel = 5;

  static AdaptiveDifficultyState record(AdaptiveDifficultyState state, {required bool correct}) {
    if (correct) {
      final streak = state.correctStreak + 1;
      if (streak >= 3) return AdaptiveDifficultyState(level: (state.level + 1).clamp(minLevel, maxLevel).toInt());
      return AdaptiveDifficultyState(level: state.level.clamp(minLevel, maxLevel), correctStreak: streak);
    }
    final streak = state.wrongStreak + 1;
    if (streak >= 2) return AdaptiveDifficultyState(level: (state.level - 1).clamp(minLevel, maxLevel));
    return AdaptiveDifficultyState(level: state.level.clamp(minLevel, maxLevel), wrongStreak: streak);
  }
}

class AdaptiveDifficultyService {
  static String _key(String activityId, String field) => 'adaptive_' + activityId + '_' + field;

  static Future<int> levelFor(String activityId) async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getInt(_key(activityId, 'level')) ?? 1).clamp(AdaptiveDifficulty.minLevel, AdaptiveDifficulty.maxLevel).toInt();
  }

  static Future<int> recordAnswer(String activityId, {required bool correct}) async {
    final prefs = await SharedPreferences.getInstance();
    final state = AdaptiveDifficultyState(
      level: prefs.getInt(_key(activityId, 'level')) ?? 1,
      correctStreak: prefs.getInt(_key(activityId, 'correct')) ?? 0,
      wrongStreak: prefs.getInt(_key(activityId, 'wrong')) ?? 0,
    );
    final next = AdaptiveDifficulty.record(state, correct: correct);
    await prefs.setInt(_key(activityId, 'level'), next.level);
    await prefs.setInt(_key(activityId, 'correct'), next.correctStreak);
    await prefs.setInt(_key(activityId, 'wrong'), next.wrongStreak);
    return next.level;
  }

  static Future<void> reset(String activityId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key(activityId, 'level'));
    await prefs.remove(_key(activityId, 'correct'));
    await prefs.remove(_key(activityId, 'wrong'));
  }
}
