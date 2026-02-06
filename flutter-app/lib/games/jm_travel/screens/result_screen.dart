/// Result screen - Shows completion results
import 'package:flutter/material.dart';
import '../../../core/models/player_progress.dart';
import '../../../core/services/progress_service.dart';
import '../theme/jm_theme.dart';

class ResultScreen extends StatefulWidget {
  final String stageId;
  final String subStageId;
  final bool completed;
  final int timeSeconds;
  final int hintsUsed;
  final int timeLimitSeconds;

  const ResultScreen({
    super.key,
    required this.stageId,
    required this.subStageId,
    required this.completed,
    required this.timeSeconds,
    required this.hintsUsed,
    required this.timeLimitSeconds,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  late int _stars;

  @override
  void initState() {
    super.initState();

    // Calculate stars
    _stars = SubStageProgress.calculateStars(
      timeLimitSeconds: widget.timeLimitSeconds,
      completionTimeSeconds: widget.timeSeconds,
      hintsUsed: widget.hintsUsed,
    );

    // Save progress
    _saveProgress();

    // Setup animations
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.elasticOut,
      ),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.5, curve: Curves.easeIn),
      ),
    );

    _controller.forward();
  }

  Future<void> _saveProgress() async {
    final progress = await ProgressService.loadProgress('jm_travel');

    await ProgressService.updateSubStageProgress(
      currentProgress: progress,
      stageId: widget.stageId,
      subStageId: widget.subStageId,
      completionTimeSeconds: widget.timeSeconds,
      hintsUsed: widget.hintsUsed,
      timeLimitSeconds: widget.timeLimitSeconds,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              widget.completed ? JMTheme.successGreen : JMTheme.errorRed,
              widget.completed ? JMTheme.primaryBlue : JMTheme.errorRed.withOpacity(0.7),
            ],
          ),
        ),
        child: SafeArea(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Opacity(
                opacity: _fadeAnimation.value,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Result icon
                        Transform.scale(
                          scale: _scaleAnimation.value,
                          child: Container(
                            width: 120,
                            height: 120,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.2),
                                  blurRadius: 20,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: Icon(
                              widget.completed ? Icons.check_circle : Icons.cancel,
                              size: 80,
                              color: widget.completed ? JMTheme.successGreen : JMTheme.errorRed,
                            ),
                          ),
                        ),

                        const SizedBox(height: 32),

                        // Title
                        Text(
                          widget.completed ? 'Puzzle Completed!' : 'Puzzle Failed',
                          style: JMTheme.titleLarge.copyWith(
                            fontSize: 36,
                            color: JMTheme.textLight,
                            shadows: [
                              Shadow(
                                color: Colors.black.withOpacity(0.3),
                                offset: const Offset(0, 4),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                        ),

                        if (widget.completed) ...[
                          const SizedBox(height: 24),

                          // Stars
                          Transform.scale(
                            scale: _scaleAnimation.value,
                            child: JMTheme.buildStars(_stars, size: 48),
                          ),

                          const SizedBox(height: 32),

                          // Stats card
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.2),
                                  blurRadius: 16,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                if (widget.timeLimitSeconds > 0)
                                  _buildStatRow(
                                    icon: Icons.timer,
                                    label: 'Time',
                                    value: _formatTime(widget.timeSeconds),
                                  ),
                                if (widget.timeLimitSeconds > 0)
                                  const Divider(height: 24),
                                _buildStatRow(
                                  icon: Icons.lightbulb,
                                  label: 'Hints Used',
                                  value: '${widget.hintsUsed}',
                                ),
                                const Divider(height: 24),
                                _buildStatRow(
                                  icon: Icons.star,
                                  label: 'Stars Earned',
                                  value: '${_stars}/3',
                                ),
                              ],
                            ),
                          ),
                        ],

                        const SizedBox(height: 48),

                        // Buttons
                        Column(
                          children: [
                            // Continue/Retry button
                            ElevatedButton(
                              onPressed: () {
                                // TODO: Navigate to next sub-stage or back to world map
                                Navigator.of(context).popUntil((route) => route.isFirst);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: widget.completed
                                    ? JMTheme.successGreen
                                    : JMTheme.errorRed,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 48,
                                  vertical: 20,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                elevation: 8,
                              ),
                              child: Text(
                                widget.completed ? 'CONTINUE' : 'RETRY',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.5,
                                ),
                              ),
                            ),

                            const SizedBox(height: 16),

                            // Back to map button
                            TextButton(
                              onPressed: () {
                                Navigator.of(context).popUntil((route) => route.isFirst);
                              },
                              child: Text(
                                'Back to World Map',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.9),
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildStatRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 24, color: JMTheme.primaryBlue),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            label,
            style: JMTheme.bodyLarge,
          ),
        ),
        Text(
          value,
          style: JMTheme.titleSmall.copyWith(
            color: JMTheme.primaryBlue,
          ),
        ),
      ],
    );
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }
}
