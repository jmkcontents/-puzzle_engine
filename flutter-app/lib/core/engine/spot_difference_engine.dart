/// Spot the Difference Puzzle Engine
/// Agent B: Flutter Core Engine

import 'package:flutter/material.dart';
import '../models/spot_difference_data.dart';
import '../models/region.dart';
import 'puzzle_engine.dart';

class SpotDifferenceEngine extends PuzzleEngine {
  SpotDifferenceData? _data;
  final Set<int> _foundAnswers = {};
  double _scaleX = 1.0;
  double _scaleY = 1.0;

  /// Initialize with puzzle data and scale factors
  @override
  void initialize(Map<String, dynamic> puzzleData) {
    _data = SpotDifferenceData.fromJson(puzzleData);
    _foundAnswers.clear();
  }

  /// Set scale factors for coordinate conversion
  ///
  /// Call this when you know the display size of the images.
  /// Example:
  /// ```dart
  /// engine.setScale(
  ///   displayWidth / originalWidth,
  ///   displayHeight / originalHeight,
  /// );
  /// ```
  void setScale(double scaleX, double scaleY) {
    _scaleX = scaleX;
    _scaleY = scaleY;
  }

  /// Handle touch at display coordinates
  ///
  /// Converts display coordinates to original image coordinates
  /// and tests against all unfound answers.
  ///
  /// Returns true if a difference was found, false if miss.
  @override
  bool handleTouch(double x, double y) {
    if (_data == null) return false;

    // Convert display coordinates to original image coordinates
    final originalX = x / _scaleX;
    final originalY = y / _scaleY;
    final touchPoint = Offset(originalX, originalY);

    // Check each unfound answer
    for (final answer in _data!.answers) {
      if (_foundAnswers.contains(answer.id)) {
        continue; // Already found
      }

      // Test hit with radius
      final hit = answer.region.hits(
        touchPoint,
        hitRadius: answer.hitRadius.toDouble(),
      );

      if (hit) {
        _foundAnswers.add(answer.id);
        return true; // Found!
      }
    }

    return false; // Miss
  }

  /// Check if puzzle is completed
  @override
  bool isCompleted() {
    if (_data == null) return false;
    return _foundAnswers.length == _data!.totalDifferences;
  }

  /// Get current progress (0.0 to 1.0)
  @override
  double getProgress() {
    if (_data == null) return 0.0;
    return _foundAnswers.length / _data!.totalDifferences;
  }

  /// Get number of differences found
  int get foundCount => _foundAnswers.length;

  /// Get total number of differences
  int get totalCount => _data?.totalDifferences ?? 0;

  /// Check if a specific answer was found
  bool isAnswerFound(int answerId) {
    return _foundAnswers.contains(answerId);
  }

  /// Get list of found answer IDs
  List<int> get foundAnswerIds => _foundAnswers.toList();

  /// Get list of unfound answers
  List<SpotDifferenceAnswer> getUnfoundAnswers() {
    if (_data == null) return [];
    return _data!.answers
        .where((answer) => !_foundAnswers.contains(answer.id))
        .toList();
  }

  /// Get answer by ID
  SpotDifferenceAnswer? getAnswer(int answerId) {
    return _data?.answers.firstWhere((a) => a.id == answerId);
  }

  /// Get all answers
  List<SpotDifferenceAnswer> getAllAnswers() {
    return _data?.answers ?? [];
  }

  /// Get scaled region for display
  ///
  /// Use this to draw hit areas or found markers on screen.
  Rect getScaledRegion(Region region) {
    return region.toScaledRect(scaleX: _scaleX, scaleY: _scaleY);
  }

  /// Get puzzle data
  SpotDifferenceData? get data => _data;

  /// Get time limit in seconds (null if no limit)
  int? get timeLimitSeconds => _data?.timeLimitSeconds;

  /// Reset puzzle state
  void reset() {
    _foundAnswers.clear();
  }

  @override
  void dispose() {
    _foundAnswers.clear();
    _data = null;
  }
}
