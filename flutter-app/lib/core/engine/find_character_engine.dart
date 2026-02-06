/// Find the Character Puzzle Engine
/// Agent B: Flutter Core Engine

import 'package:flutter/material.dart';
import '../models/find_character_data.dart';
import '../models/region.dart';
import 'puzzle_engine.dart';

class FindCharacterEngine extends PuzzleEngine {
  FindCharacterData? _data;
  bool _characterFound = false;
  double _scaleX = 1.0;
  double _scaleY = 1.0;

  /// Initialize with puzzle data
  @override
  void initialize(Map<String, dynamic> puzzleData) {
    _data = FindCharacterData.fromJson(puzzleData);
    _characterFound = false;
  }

  /// Set scale factors for coordinate conversion
  ///
  /// Call this when you know the display size of the image.
  void setScale(double scaleX, double scaleY) {
    _scaleX = scaleX;
    _scaleY = scaleY;
  }

  /// Handle touch at display coordinates
  ///
  /// Returns true if character was found, false if miss or decoy hit.
  @override
  bool handleTouch(double x, double y) {
    if (_data == null || _characterFound) return false;

    // Convert display coordinates to original image coordinates
    final originalX = x / _scaleX;
    final originalY = y / _scaleY;
    final touchPoint = Offset(originalX, originalY);

    // Check if character was hit
    final characterHit = _data!.character.region.hits(
      touchPoint,
      hitRadius: _data!.character.hitRadius.toDouble(),
    );

    if (characterHit) {
      _characterFound = true;
      return true; // Success!
    }

    // Check if decoy was hit (for feedback purposes)
    for (final decoy in _data!.decoys) {
      final decoyHit = decoy.region.containsPoint(touchPoint);
      if (decoyHit) {
        return false; // Hit decoy, not character
      }
    }

    return false; // Miss
  }

  /// Check if puzzle is completed
  @override
  bool isCompleted() {
    return _characterFound;
  }

  /// Get current progress (0.0 to 1.0)
  @override
  double getProgress() {
    return _characterFound ? 1.0 : 0.0;
  }

  /// Check if character has been found
  bool get isCharacterFound => _characterFound;

  /// Get character info
  CharacterInfo? get character => _data?.character;

  /// Get all decoys
  List<DecoyInfo> getDecoys() {
    return _data?.decoys ?? [];
  }

  /// Get zoom configuration
  ZoomConfig? get zoomConfig => _data?.zoom;

  /// Get scaled region for display
  ///
  /// Use this to draw hit areas or found markers on screen.
  Rect getScaledRegion(Region region) {
    return region.toScaledRect(scaleX: _scaleX, scaleY: _scaleY);
  }

  /// Get character's scaled region
  Rect? getCharacterScaledRegion() {
    if (_data == null) return null;
    return getScaledRegion(_data!.character.region);
  }

  /// Get puzzle data
  FindCharacterData? get data => _data;

  /// Get time limit in seconds (null if no limit)
  int? get timeLimitSeconds => _data?.timeLimitSeconds;

  /// Reset puzzle state
  void reset() {
    _characterFound = false;
  }

  @override
  void dispose() {
    _characterFound = false;
    _data = null;
  }
}
