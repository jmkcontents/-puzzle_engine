/// Hidden Object Puzzle Engine
/// Agent B: Flutter Core Engine

import 'package:flutter/material.dart';
import '../models/hidden_object_data.dart';
import '../models/region.dart';
import 'puzzle_engine.dart';

class HiddenObjectEngine extends PuzzleEngine {
  HiddenObjectData? _data;
  final Set<String> _foundItems = {};
  double _scaleX = 1.0;
  double _scaleY = 1.0;

  /// Initialize with puzzle data
  @override
  void initialize(Map<String, dynamic> puzzleData) {
    _data = HiddenObjectData.fromJson(puzzleData);
    _foundItems.clear();
  }

  /// Set scale factors for coordinate conversion
  void setScale(double scaleX, double scaleY) {
    _scaleX = scaleX;
    _scaleY = scaleY;
  }

  /// Handle touch at display coordinates
  ///
  /// Returns true if an unfound item was found, false if miss or already found.
  @override
  bool handleTouch(double x, double y) {
    if (_data == null) return false;

    // Convert display coordinates to original image coordinates
    final originalX = x / _scaleX;
    final originalY = y / _scaleY;
    final touchPoint = Offset(originalX, originalY);

    // Check each unfound item
    for (final item in _data!.items) {
      if (_foundItems.contains(item.id)) {
        continue; // Already found
      }

      // Test hit with radius
      final hit = item.region.hits(
        touchPoint,
        hitRadius: item.hitRadius.toDouble(),
      );

      if (hit) {
        _foundItems.add(item.id);
        return true; // Found!
      }
    }

    return false; // Miss
  }

  /// Check if puzzle is completed
  @override
  bool isCompleted() {
    if (_data == null) return false;
    return _foundItems.length == _data!.totalItems;
  }

  /// Get current progress (0.0 to 1.0)
  @override
  double getProgress() {
    if (_data == null) return 0.0;
    return _foundItems.length / _data!.totalItems;
  }

  /// Get number of items found
  int get foundCount => _foundItems.length;

  /// Get total number of items
  int get totalCount => _data?.totalItems ?? 0;

  /// Check if a specific item was found
  bool isItemFound(String itemId) {
    return _foundItems.contains(itemId);
  }

  /// Get list of found item IDs
  List<String> get foundItemIds => _foundItems.toList();

  /// Get list of unfound items
  List<HiddenItemInfo> getUnfoundItems() {
    if (_data == null) return [];
    return _data!.items
        .where((item) => !_foundItems.contains(item.id))
        .toList();
  }

  /// Get item by ID
  HiddenItemInfo? getItem(String itemId) {
    return _data?.getItemById(itemId);
  }

  /// Get all items
  List<HiddenItemInfo> getAllItems() {
    return _data?.items ?? [];
  }

  /// Get scaled region for display
  ///
  /// Use this to draw hit areas or found markers on screen.
  Rect getScaledRegion(Region region) {
    return region.toScaledRect(scaleX: _scaleX, scaleY: _scaleY);
  }

  /// Get item's scaled region by ID
  Rect? getItemScaledRegion(String itemId) {
    final item = getItem(itemId);
    if (item == null) return null;
    return getScaledRegion(item.region);
  }

  /// Get puzzle data
  HiddenObjectData? get data => _data;

  /// Get time limit in seconds (null if no limit)
  int? get timeLimitSeconds => _data?.timeLimitSeconds;

  /// Get hint for a specific item
  String? getHintForItem(String itemId, String languageCode) {
    if (_data == null) return null;

    for (final hint in _data!.hints) {
      if (hint.itemId == itemId) {
        return hint.getText(languageCode);
      }
    }
    return null;
  }

  /// Reset puzzle state
  void reset() {
    _foundItems.clear();
  }

  @override
  void dispose() {
    _foundItems.clear();
    _data = null;
  }
}
