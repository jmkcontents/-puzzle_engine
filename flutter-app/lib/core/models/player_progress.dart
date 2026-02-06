/// Player progress tracking model
/// Stores completion status, stars, and unlock states

class PlayerProgress {
  final String gameId;
  final Map<String, StageProgress> stageProgress;
  final bool adRemovalPurchased;
  final bool fullUnlockPurchased;

  PlayerProgress({
    required this.gameId,
    Map<String, StageProgress>? stageProgress,
    this.adRemovalPurchased = false,
    this.fullUnlockPurchased = false,
  }) : stageProgress = stageProgress ?? {};

  /// Create empty progress
  factory PlayerProgress.empty(String gameId) {
    return PlayerProgress(gameId: gameId);
  }

  /// Create from JSON (for persistence)
  factory PlayerProgress.fromJson(Map<String, dynamic> json) {
    final stageProgressMap = <String, StageProgress>{};
    if (json['stage_progress'] != null) {
      (json['stage_progress'] as Map<String, dynamic>).forEach((key, value) {
        stageProgressMap[key] = StageProgress.fromJson(value as Map<String, dynamic>);
      });
    }

    return PlayerProgress(
      gameId: json['game_id'] as String,
      stageProgress: stageProgressMap,
      adRemovalPurchased: json['ad_removal_purchased'] as bool? ?? false,
      fullUnlockPurchased: json['full_unlock_purchased'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'game_id': gameId,
      'stage_progress': stageProgress.map((key, value) => MapEntry(key, value.toJson())),
      'ad_removal_purchased': adRemovalPurchased,
      'full_unlock_purchased': fullUnlockPurchased,
    };
  }

  /// Get progress for a specific stage
  StageProgress getStageProgress(String stageId) {
    return stageProgress[stageId] ?? StageProgress(stageId: stageId);
  }

  /// Check if stage is unlocked
  bool isStageUnlocked(String stageId) {
    return stageProgress[stageId]?.unlocked ?? false;
  }

  /// Check if stage is completed (all sub-stages cleared)
  bool isStageCompleted(String stageId) {
    return stageProgress[stageId]?.isCompleted ?? false;
  }

  /// Get total stars earned
  int get totalStars {
    return stageProgress.values.fold(0, (sum, stage) => sum + stage.totalStars);
  }

  /// Create a copy with updated stage progress
  PlayerProgress copyWithStageProgress(String stageId, StageProgress progress) {
    final newStageProgress = Map<String, StageProgress>.from(stageProgress);
    newStageProgress[stageId] = progress;

    return PlayerProgress(
      gameId: gameId,
      stageProgress: newStageProgress,
      adRemovalPurchased: adRemovalPurchased,
      fullUnlockPurchased: fullUnlockPurchased,
    );
  }

  /// Create a copy with updated IAP status
  PlayerProgress copyWithIAP({
    bool? adRemoval,
    bool? fullUnlock,
  }) {
    return PlayerProgress(
      gameId: gameId,
      stageProgress: stageProgress,
      adRemovalPurchased: adRemoval ?? adRemovalPurchased,
      fullUnlockPurchased: fullUnlock ?? fullUnlockPurchased,
    );
  }
}

class StageProgress {
  final String stageId;
  final bool unlocked;
  final Map<String, SubStageProgress> subStageProgress;

  StageProgress({
    required this.stageId,
    this.unlocked = false,
    Map<String, SubStageProgress>? subStageProgress,
  }) : subStageProgress = subStageProgress ?? {};

  factory StageProgress.fromJson(Map<String, dynamic> json) {
    final subProgressMap = <String, SubStageProgress>{};
    if (json['sub_stage_progress'] != null) {
      (json['sub_stage_progress'] as Map<String, dynamic>).forEach((key, value) {
        subProgressMap[key] = SubStageProgress.fromJson(value as Map<String, dynamic>);
      });
    }

    return StageProgress(
      stageId: json['stage_id'] as String,
      unlocked: json['unlocked'] as bool? ?? false,
      subStageProgress: subProgressMap,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'stage_id': stageId,
      'unlocked': unlocked,
      'sub_stage_progress': subStageProgress.map((key, value) => MapEntry(key, value.toJson())),
    };
  }

  /// Get progress for a specific sub-stage
  SubStageProgress getSubStageProgress(String subStageId) {
    return subStageProgress[subStageId] ?? SubStageProgress(subStageId: subStageId);
  }

  /// Check if sub-stage is completed
  bool isSubStageCompleted(String subStageId) {
    return subStageProgress[subStageId]?.completed ?? false;
  }

  /// Get total stars earned in this stage
  int get totalStars {
    return subStageProgress.values.fold(0, (sum, sub) => sum + sub.stars);
  }

  /// Check if all sub-stages are completed
  bool get isCompleted {
    return subStageProgress.isNotEmpty &&
        subStageProgress.values.every((sub) => sub.completed);
  }

  /// Create a copy with updated sub-stage progress
  StageProgress copyWithSubStageProgress(String subStageId, SubStageProgress progress) {
    final newSubStageProgress = Map<String, SubStageProgress>.from(subStageProgress);
    newSubStageProgress[subStageId] = progress;

    return StageProgress(
      stageId: stageId,
      unlocked: unlocked,
      subStageProgress: newSubStageProgress,
    );
  }

  /// Create a copy with unlocked status
  StageProgress copyWithUnlocked(bool unlocked) {
    return StageProgress(
      stageId: stageId,
      unlocked: unlocked,
      subStageProgress: subStageProgress,
    );
  }
}

class SubStageProgress {
  final String subStageId;
  final bool completed;
  final int stars; // 0-3 stars
  final int bestTimeSeconds; // Best completion time
  final int hintsUsed; // Number of hints used
  final DateTime? completedAt;

  SubStageProgress({
    required this.subStageId,
    this.completed = false,
    this.stars = 0,
    this.bestTimeSeconds = 0,
    this.hintsUsed = 0,
    this.completedAt,
  });

  factory SubStageProgress.fromJson(Map<String, dynamic> json) {
    return SubStageProgress(
      subStageId: json['sub_stage_id'] as String,
      completed: json['completed'] as bool? ?? false,
      stars: json['stars'] as int? ?? 0,
      bestTimeSeconds: json['best_time_seconds'] as int? ?? 0,
      hintsUsed: json['hints_used'] as int? ?? 0,
      completedAt: json['completed_at'] != null
          ? DateTime.parse(json['completed_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'sub_stage_id': subStageId,
      'completed': completed,
      'stars': stars,
      'best_time_seconds': bestTimeSeconds,
      'hints_used': hintsUsed,
      'completed_at': completedAt?.toIso8601String(),
    };
  }

  /// Calculate stars based on completion time and hints
  /// 3 stars: Fast time, no hints
  /// 2 stars: Medium time, 0-1 hints
  /// 1 star: Completed with 2+ hints or slow time
  static int calculateStars({
    required int timeLimitSeconds,
    required int completionTimeSeconds,
    required int hintsUsed,
  }) {
    if (timeLimitSeconds == 0) {
      // No time limit puzzles (find character)
      if (hintsUsed == 0) return 3;
      if (hintsUsed == 1) return 2;
      return 1;
    }

    final timeRatio = completionTimeSeconds / timeLimitSeconds;

    if (hintsUsed == 0 && timeRatio < 0.5) {
      return 3; // Fast completion, no hints
    } else if (hintsUsed <= 1 && timeRatio < 0.75) {
      return 2; // Medium completion
    } else {
      return 1; // Slow or many hints
    }
  }

  /// Create a copy with updated completion
  SubStageProgress copyWithCompletion({
    required int timeSeconds,
    required int hintsUsed,
    required int stars,
  }) {
    return SubStageProgress(
      subStageId: subStageId,
      completed: true,
      stars: stars,
      bestTimeSeconds: bestTimeSeconds == 0 ? timeSeconds : (timeSeconds < bestTimeSeconds ? timeSeconds : bestTimeSeconds),
      hintsUsed: hintsUsed,
      completedAt: DateTime.now(),
    );
  }
}
