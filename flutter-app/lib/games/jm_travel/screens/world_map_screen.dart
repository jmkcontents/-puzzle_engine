/// World map screen - Stage selection
import 'package:flutter/material.dart';
import '../../../core/models/game_config.dart';
import '../../../core/models/player_progress.dart';
import '../../../core/services/progress_service.dart';
import '../../../core/services/data_loader.dart';
import '../theme/jm_theme.dart';
import '../widgets/stage_node.dart';
import 'collection_screen.dart';

class WorldMapScreen extends StatefulWidget {
  const WorldMapScreen({super.key});

  @override
  State<WorldMapScreen> createState() => _WorldMapScreenState();
}

class _WorldMapScreenState extends State<WorldMapScreen> {
  late Future<_WorldMapData> _dataFuture;

  @override
  void initState() {
    super.initState();
    _dataFuture = _loadData();
  }

  Future<_WorldMapData> _loadData() async {
    // TODO: Replace with actual game.json path
    const gameId = 'jm_travel';

    // For now, create dummy data
    // In real app, load from assets/jm_travel/game.json
    final gameConfig = GameConfig(
      gameId: gameId,
      gameName: 'Find JM!',
      version: '1.0.0',
      character: CharacterInfo(
        name: 'JM',
        description: 'Travel YouTuber',
      ),
      stages: [
        StageInfo(
          stageId: 'japan',
          stageName: 'Japan — Tokyo',
          order: 1,
          unlockType: UnlockType.free,
          thumbnail: 'ui/stage_thumbnails/japan.webp',
          introImage: 'ui/jm_intros/japan.webp',
          introText: "Today we're in Tokyo! Can you find me in the crowd?",
          subStages: ['sub1', 'sub2', 'sub3', 'sub4', 'sub5'],
        ),
        StageInfo(
          stageId: 'thailand',
          stageName: 'Thailand — Bangkok',
          order: 2,
          unlockType: UnlockType.adReward,
          thumbnail: 'ui/stage_thumbnails/thailand.webp',
          introImage: 'ui/jm_intros/thailand.webp',
          introText: 'Sawasdee! Bangkok is amazing! Try to spot me!',
          subStages: ['sub1', 'sub2', 'sub3', 'sub4', 'sub5'],
        ),
        StageInfo(
          stageId: 'france',
          stageName: 'France — Paris',
          order: 3,
          unlockType: UnlockType.prevClear,
          thumbnail: 'ui/stage_thumbnails/france.webp',
          introImage: 'ui/jm_intros/france.webp',
          introText: 'Bonjour! Paris is beautiful! Find me!',
          subStages: ['sub1', 'sub2', 'sub3', 'sub4', 'sub5'],
        ),
      ],
    );

    final progress = await ProgressService.loadProgress(gameId);

    // Unlock first stage by default
    if (!progress.isStageUnlocked('japan')) {
      await ProgressService.unlockStage(
        currentProgress: progress,
        stageId: 'japan',
      );
    }

    return _WorldMapData(
      gameConfig: gameConfig,
      progress: await ProgressService.loadProgress(gameId),
    );
  }

  void _refreshData() {
    setState(() {
      _dataFuture = _loadData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('World Map'),
        actions: [
          IconButton(
            icon: const Icon(Icons.collections),
            onPressed: () async {
              await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const CollectionScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<_WorldMapData>(
        future: _dataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: JMTheme.errorRed),
                  const SizedBox(height: 16),
                  Text(
                    'Error loading data',
                    style: JMTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${snapshot.error}',
                    style: JMTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          final data = snapshot.data!;
          final gameConfig = data.gameConfig;
          final progress = data.progress;

          return Stack(
            children: [
              // Background gradient
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      JMTheme.primaryBlue.withOpacity(0.1),
                      JMTheme.backgroundLight,
                    ],
                  ),
                ),
              ),

              // Stage nodes
              ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Header
                  Center(
                    child: Column(
                      children: [
                        Text(
                          gameConfig.gameName,
                          style: JMTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Total Stars: ${progress.totalStars}',
                          style: JMTheme.bodyLarge.copyWith(
                            color: JMTheme.starGold,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Stages
                  ...gameConfig.stagesInOrder.map((stage) {
                    final stageProgress = progress.getStageProgress(stage.stageId);
                    final isUnlocked = progress.isStageUnlocked(stage.stageId) ||
                        progress.fullUnlockPurchased;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 24),
                      child: StageNode(
                        stage: stage,
                        stageProgress: stageProgress,
                        isUnlocked: isUnlocked,
                        onTap: isUnlocked
                            ? () async {
                                // TODO: Navigate to stage intro or sub-stage selector
                                // For now, just print
                                debugPrint('Tapped stage: ${stage.stageId}');
                              }
                            : () {
                                _showUnlockDialog(context, stage, progress);
                              },
                      ),
                    );
                  }),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  void _showUnlockDialog(BuildContext context, StageInfo stage, PlayerProgress progress) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Stage Locked'),
          content: Text(_getUnlockMessage(stage.unlockType)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            if (stage.unlockType == UnlockType.adReward)
              ElevatedButton(
                onPressed: () async {
                  Navigator.of(context).pop();
                  // TODO: Show rewarded ad
                  // For now, just unlock
                  await ProgressService.unlockStage(
                    currentProgress: progress,
                    stageId: stage.stageId,
                  );
                  _refreshData();
                },
                child: const Text('Watch Ad'),
              ),
            if (stage.unlockType == UnlockType.iap)
              ElevatedButton(
                onPressed: () async {
                  Navigator.of(context).pop();
                  // TODO: Show IAP purchase
                  await ProgressService.purchaseFullUnlock(progress);
                  _refreshData();
                },
                child: const Text('Purchase'),
              ),
          ],
        );
      },
    );
  }

  String _getUnlockMessage(UnlockType unlockType) {
    switch (unlockType) {
      case UnlockType.free:
        return 'This stage is free to play!';
      case UnlockType.adReward:
        return 'Watch an ad to unlock this stage!';
      case UnlockType.iap:
        return 'Purchase the full unlock pack to play this stage!';
      case UnlockType.prevClear:
        return 'Complete the previous stage to unlock!';
    }
  }
}

class _WorldMapData {
  final GameConfig gameConfig;
  final PlayerProgress progress;

  _WorldMapData({
    required this.gameConfig,
    required this.progress,
  });
}
