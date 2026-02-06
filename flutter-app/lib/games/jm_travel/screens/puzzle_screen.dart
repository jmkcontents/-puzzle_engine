/// Puzzle screen - Main puzzle gameplay
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/engine/puzzle_engine.dart';
import '../../../core/engine/spot_difference_engine.dart';
import '../../../core/engine/find_character_engine.dart';
import '../../../core/engine/hidden_object_engine.dart';
import '../../../core/models/spot_difference_data.dart';
import '../../../core/models/find_character_data.dart';
import '../../../core/models/hidden_object_data.dart';
import '../../../core/services/data_loader.dart';
import '../../../core/services/timer_service.dart';
import '../../../core/services/hint_service.dart';
import '../../../core/widgets/puzzle_canvas.dart';
import '../theme/jm_theme.dart';
import 'result_screen.dart';

class PuzzleScreen extends StatefulWidget {
  final String stageId;
  final String subStageId;

  const PuzzleScreen({
    super.key,
    required this.stageId,
    required this.subStageId,
  });

  @override
  State<PuzzleScreen> createState() => _PuzzleScreenState();
}

class _PuzzleScreenState extends State<PuzzleScreen> {
  late Future<_PuzzleData> _puzzleDataFuture;
  PuzzleEngine? _engine;
  TimerService? _timerService;
  HintService? _hintService;

  int _timeRemaining = 0;
  double _progress = 0.0;

  @override
  void initState() {
    super.initState();
    _puzzleDataFuture = _loadPuzzleData();
  }

  Future<_PuzzleData> _loadPuzzleData() async {
    // Load actual puzzle data from assets
    final dataPath = 'assets/jm_travel/data/${widget.stageId}/${widget.subStageId}.json';

    final jsonString = await rootBundle.loadString(dataPath);
    final json = jsonDecode(jsonString) as Map<String, dynamic>;

    // Parse to appropriate model
    final puzzleData = await DataLoader.loadPuzzleData(dataPath);

    // Create appropriate engine based on puzzle type
    PuzzleEngine engine;
    if (puzzleData is SpotDifferenceData) {
      engine = SpotDifferenceEngine();
      engine.initialize(json);
    } else if (puzzleData is FindCharacterData) {
      engine = FindCharacterEngine();
      engine.initialize(json);
    } else if (puzzleData is HiddenObjectData) {
      engine = HiddenObjectEngine();
      engine.initialize(json);
    } else {
      throw Exception('Unknown puzzle type');
    }

    final data = puzzleData;

    // Create timer service if time limit exists
    TimerService? timerService;
    if (data.timeLimitSeconds != null) {
      timerService = TimerService(
        onTick: (remaining) {
          setState(() {
            _timeRemaining = remaining;
          });
        },
        onTimeUp: () {
          _handlePuzzleFailed();
        },
      );
      timerService.start(data.timeLimitSeconds!);
    }

    // Create hint service
    final hintService = HintService(
      hints: data.hints,
      answerRegions: [data.character.region],
    );

    return _PuzzleData(
      puzzleData: data,
      engine: engine,
      timerService: timerService,
      hintService: hintService,
    );
  }

  @override
  void dispose() {
    _timerService?.dispose();
    _engine?.dispose();
    super.dispose();
  }

  void _handleTouch(Offset imagePosition) {
    if (_engine == null) return;

    final hit = _engine!.handleTouch(imagePosition.dx, imagePosition.dy);

    if (hit) {
      setState(() {
        _progress = _engine!.getProgress();
      });

      if (_engine!.isCompleted()) {
        _handlePuzzleCompleted();
      }
    }
  }

  void _handlePuzzleCompleted() {
    final completionTime = _timerService?.complete() ?? 0;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => ResultScreen(
          stageId: widget.stageId,
          subStageId: widget.subStageId,
          completed: true,
          timeSeconds: completionTime,
          hintsUsed: _hintService?.hintsUsed ?? 0,
          timeLimitSeconds: (_puzzleDataFuture as _PuzzleData?)?.puzzleData.timeLimitSeconds ?? 0,
        ),
      ),
    );
  }

  void _handlePuzzleFailed() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: const Text('Time\'s Up!'),
          content: const Text('You ran out of time. Try again?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pop();
              },
              child: const Text('Give Up'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                setState(() {
                  _puzzleDataFuture = _loadPuzzleData();
                });
              },
              child: const Text('Retry'),
            ),
          ],
        );
      },
    );
  }

  void _showHint() {
    final hint = _hintService?.getNextHint();
    if (hint == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No more hints available')),
      );
      return;
    }

    // TODO: Show hint animation
    if (hint.text != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(hint.text!)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.stageId} - ${widget.subStageId}'),
        actions: [
          // Hint button
          IconButton(
            icon: const Icon(Icons.lightbulb_outline),
            onPressed: _showHint,
          ),

          // Progress indicator
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Center(
              child: Text(
                '${(_progress * 100).toInt()}%',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
      body: FutureBuilder<_PuzzleData>(
        future: _puzzleDataFuture,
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
                  Text('Error loading puzzle', style: JMTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text('${snapshot.error}', style: JMTheme.bodyMedium),
                ],
              ),
            );
          }

          final puzzleData = snapshot.data!;
          _engine = puzzleData.engine;
          _timerService = puzzleData.timerService;
          _hintService = puzzleData.hintService;

          return Column(
            children: [
              // Timer bar (if time limit exists)
              if (puzzleData.puzzleData.timeLimitSeconds != null)
                Container(
                  height: 8,
                  child: LinearProgressIndicator(
                    value: _timeRemaining / puzzleData.puzzleData.timeLimitSeconds!,
                    backgroundColor: Colors.grey.shade300,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      _timeRemaining < 30 ? JMTheme.errorRed : JMTheme.primaryBlue,
                    ),
                  ),
                ),

              // Puzzle canvas
              Expanded(
                child: PuzzleCanvasBuilder(
                  imagePath: _getImagePath(puzzleData.puzzleData),
                  maxScale: 4.0,
                  onTap: _handleTouch,
                  loadingWidget: const Center(
                    child: CircularProgressIndicator(),
                  ),
                  errorBuilder: (error) => Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.broken_image, size: 64),
                        const SizedBox(height: 16),
                        Text('Image not found', style: JMTheme.bodyLarge),
                        const SizedBox(height: 8),
                        ElevatedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('Go Back'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Bottom info bar
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    if (puzzleData.puzzleData.timeLimitSeconds != null)
                      _buildInfoItem(
                        icon: Icons.timer,
                        label: TimerService.formatTime(_timeRemaining),
                      ),
                    _buildInfoItem(
                      icon: Icons.lightbulb,
                      label: '${_hintService?.hintsUsed ?? 0} hints',
                    ),
                    _buildInfoItem(
                      icon: Icons.check_circle,
                      label: '${(_progress * 100).toInt()}%',
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  String _getImagePath(dynamic puzzleData) {
    if (puzzleData is SpotDifferenceData) {
      return 'assets/jm_travel/${puzzleData.originalImagePath}';
    } else if (puzzleData is FindCharacterData) {
      return 'assets/jm_travel/${puzzleData.sceneImagePath}';
    } else if (puzzleData is HiddenObjectData) {
      return 'assets/jm_travel/${puzzleData.sceneImagePath}';
    }
    return '';
  }

  Widget _buildInfoItem({required IconData icon, required String label}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 20, color: JMTheme.primaryBlue),
        const SizedBox(width: 8),
        Text(label, style: JMTheme.bodyMedium),
      ],
    );
  }
}

class _PuzzleData {
  final dynamic puzzleData; // Can be SpotDifferenceData, FindCharacterData, or HiddenObjectData
  final PuzzleEngine engine;
  final TimerService? timerService;
  final HintService hintService;

  _PuzzleData({
    required this.puzzleData,
    required this.engine,
    this.timerService,
    required this.hintService,
  });
}
