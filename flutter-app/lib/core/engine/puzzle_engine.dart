/// Abstract base class for all puzzle engines
/// Agent B: Flutter Core Engine
abstract class PuzzleEngine {
  /// Initialize the puzzle with data
  void initialize(Map<String, dynamic> puzzleData);

  /// Handle touch at given coordinates
  bool handleTouch(double x, double y);

  /// Check if puzzle is completed
  bool isCompleted();

  /// Get current progress (0.0 to 1.0)
  double getProgress();

  /// Dispose resources
  void dispose();
}
