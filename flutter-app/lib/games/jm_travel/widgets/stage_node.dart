/// Stage node widget - Displays stage on world map
import 'package:flutter/material.dart';
import '../../../core/models/game_config.dart';
import '../../../core/models/player_progress.dart';
import '../theme/jm_theme.dart';

class StageNode extends StatelessWidget {
  final StageInfo stage;
  final StageProgress stageProgress;
  final bool isUnlocked;
  final VoidCallback onTap;

  const StageNode({
    super.key,
    required this.stage,
    required this.stageProgress,
    required this.isUnlocked,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: JMTheme.stageNodeDecoration.copyWith(
          gradient: isUnlocked
              ? JMTheme.stageNodeDecoration.gradient
              : LinearGradient(
                  colors: [
                    Colors.grey.shade400,
                    Colors.grey.shade500,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              // Background thumbnail (placeholder)
              Positioned.fill(
                child: Container(
                  color: Colors.black.withOpacity(isUnlocked ? 0.2 : 0.5),
                  child: isUnlocked
                      ? null
                      : const Center(
                          child: Icon(
                            Icons.lock,
                            size: 64,
                            color: Colors.white54,
                          ),
                        ),
                ),
              ),

              // Content
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Stage name
                    Text(
                      stage.stageName,
                      style: JMTheme.titleMedium.copyWith(
                        color: JMTheme.textLight,
                        shadows: [
                          Shadow(
                            color: Colors.black.withOpacity(0.5),
                            offset: const Offset(0, 2),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Progress
                    if (isUnlocked) ...[
                      Row(
                        children: [
                          // Stars
                          JMTheme.buildStars(stageProgress.totalStars ~/ stage.subStages.length),
                          const SizedBox(width: 8),

                          // Progress text
                          Text(
                            '${_getCompletedCount()}/${stage.subStages.length}',
                            style: JMTheme.bodyMedium.copyWith(
                              color: JMTheme.textLight,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      // Progress bar
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: _getProgress(),
                          minHeight: 6,
                          backgroundColor: Colors.white24,
                          valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      ),
                    ] else ...[
                      // Unlock type hint
                      Row(
                        children: [
                          Icon(
                            _getUnlockIcon(),
                            size: 16,
                            color: JMTheme.textLight,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _getUnlockText(),
                              style: JMTheme.bodyMedium.copyWith(
                                color: JMTheme.textLight,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),

              // Completion badge
              if (stageProgress.isCompleted)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: JMTheme.successGreen,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  int _getCompletedCount() {
    return stageProgress.subStageProgress.values.where((sub) => sub.completed).length;
  }

  double _getProgress() {
    if (stage.subStages.isEmpty) return 0.0;
    return _getCompletedCount() / stage.subStages.length;
  }

  IconData _getUnlockIcon() {
    switch (stage.unlockType) {
      case UnlockType.free:
        return Icons.play_circle_outline;
      case UnlockType.adReward:
        return Icons.video_library;
      case UnlockType.iap:
        return Icons.shopping_cart;
      case UnlockType.prevClear:
        return Icons.lock_clock;
    }
  }

  String _getUnlockText() {
    switch (stage.unlockType) {
      case UnlockType.free:
        return 'Free to play';
      case UnlockType.adReward:
        return 'Watch ad to unlock';
      case UnlockType.iap:
        return 'Purchase to unlock';
      case UnlockType.prevClear:
        return 'Clear previous stage';
    }
  }
}
