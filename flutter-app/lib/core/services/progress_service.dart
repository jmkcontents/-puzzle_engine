/// Progress persistence service using SharedPreferences
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/player_progress.dart';

class ProgressService {
  static const String _progressKey = 'player_progress';

  /// Save progress to local storage
  static Future<void> saveProgress(PlayerProgress progress) async {
    final prefs = await SharedPreferences.getInstance();
    final json = jsonEncode(progress.toJson());
    await prefs.setString(_progressKey, json);
  }

  /// Load progress from local storage
  static Future<PlayerProgress> loadProgress(String gameId) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_progressKey);

    if (jsonString == null) {
      // First time playing - create empty progress
      final progress = PlayerProgress.empty(gameId);
      await saveProgress(progress);
      return progress;
    }

    try {
      final json = jsonDecode(jsonString) as Map<String, dynamic>;
      return PlayerProgress.fromJson(json);
    } catch (e) {
      // Corrupted data - reset
      final progress = PlayerProgress.empty(gameId);
      await saveProgress(progress);
      return progress;
    }
  }

  /// Clear all progress (for testing)
  static Future<void> clearProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_progressKey);
  }

  /// Update sub-stage progress
  static Future<void> updateSubStageProgress({
    required PlayerProgress currentProgress,
    required String stageId,
    required String subStageId,
    required int completionTimeSeconds,
    required int hintsUsed,
    required int timeLimitSeconds,
  }) async {
    // Calculate stars
    final stars = SubStageProgress.calculateStars(
      timeLimitSeconds: timeLimitSeconds,
      completionTimeSeconds: completionTimeSeconds,
      hintsUsed: hintsUsed,
    );

    // Get current stage progress
    final stageProgress = currentProgress.getStageProgress(stageId);
    final subProgress = stageProgress.getSubStageProgress(subStageId);

    // Update sub-stage progress
    final newSubProgress = subProgress.copyWithCompletion(
      timeSeconds: completionTimeSeconds,
      hintsUsed: hintsUsed,
      stars: stars,
    );

    // Update stage progress
    final newStageProgress = stageProgress.copyWithSubStageProgress(
      subStageId,
      newSubProgress,
    );

    // Update player progress
    final newProgress = currentProgress.copyWithStageProgress(
      stageId,
      newStageProgress,
    );

    // Save to storage
    await saveProgress(newProgress);
  }

  /// Unlock a stage
  static Future<void> unlockStage({
    required PlayerProgress currentProgress,
    required String stageId,
  }) async {
    final stageProgress = currentProgress.getStageProgress(stageId);
    final newStageProgress = stageProgress.copyWithUnlocked(true);
    final newProgress = currentProgress.copyWithStageProgress(stageId, newStageProgress);
    await saveProgress(newProgress);
  }

  /// Purchase ad removal
  static Future<void> purchaseAdRemoval(PlayerProgress currentProgress) async {
    final newProgress = currentProgress.copyWithIAP(adRemoval: true);
    await saveProgress(newProgress);
  }

  /// Purchase full unlock
  static Future<void> purchaseFullUnlock(PlayerProgress currentProgress) async {
    final newProgress = currentProgress.copyWithIAP(fullUnlock: true);
    await saveProgress(newProgress);
  }
}
