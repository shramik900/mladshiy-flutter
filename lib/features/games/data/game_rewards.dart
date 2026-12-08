import 'package:shared_preferences/shared_preferences.dart';

import '../../../shared/sound_service.dart';

/// Local-only game statistics and feedback. No account or network is required.
class GameRewards {
  static Future<void> recordWin(String gameId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('game_${gameId}_wins', (prefs.getInt('game_${gameId}_wins') ?? 0) + 1);
    await prefs.setInt('game_stars', (prefs.getInt('game_stars') ?? 0) + 1);
    await prefs.setInt('games_completed', (prefs.getInt('games_completed') ?? 0) + 1);
    final now = DateTime.now();
    final day = '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final dailyKey = 'daily_${day}_games';
    await prefs.setInt(dailyKey, (prefs.getInt(dailyKey) ?? 0) + 1);
    final dailyStarsKey = 'daily_${day}_stars';
    await prefs.setInt(dailyStarsKey, (prefs.getInt(dailyStarsKey) ?? 0) + 1);
    await SoundService.success();
  }

  static Future<void> tapFeedback() => SoundService.tap();
  static Future<void> dropFeedback() => SoundService.drop();
  static Future<void> mistakeFeedback() => SoundService.mistake();
}
