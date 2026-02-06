/// Data Loader Service
/// Loads and parses puzzle data JSON files
/// Agent B: Flutter Core Services

import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/spot_difference_data.dart';
import '../models/find_character_data.dart';
import '../models/hidden_object_data.dart';
import '../models/puzzle_type.dart';

/// Exception thrown when puzzle data loading fails
class PuzzleDataLoadException implements Exception {
  final String message;
  final String? filePath;
  final dynamic originalError;

  PuzzleDataLoadException(
    this.message, {
    this.filePath,
    this.originalError,
  });

  @override
  String toString() {
    final buffer = StringBuffer('PuzzleDataLoadException: $message');
    if (filePath != null) buffer.write(' (file: $filePath)');
    if (originalError != null) buffer.write('\nCaused by: $originalError');
    return buffer.toString();
  }
}

/// Data loader service for puzzle JSON files
class DataLoader {
  /// Load puzzle data from asset bundle
  ///
  /// Automatically detects puzzle type and returns appropriate model.
  ///
  /// Example:
  /// ```dart
  /// final data = await DataLoader.loadPuzzleData(
  ///   'assets/jm_travel/data/japan/sub1.json'
  /// );
  /// ```
  static Future<dynamic> loadPuzzleData(String assetPath) async {
    try {
      // Load JSON string from assets
      final jsonString = await rootBundle.loadString(assetPath);

      // Parse JSON
      final Map<String, dynamic> json = jsonDecode(jsonString);

      // Validate required fields
      if (!json.containsKey('puzzle_type')) {
        throw PuzzleDataLoadException(
          'Missing required field: puzzle_type',
          filePath: assetPath,
        );
      }

      // Parse puzzle type
      final puzzleTypeStr = json['puzzle_type'] as String;
      final puzzleType = PuzzleType.fromString(puzzleTypeStr);

      // Create appropriate model based on type
      switch (puzzleType) {
        case PuzzleType.spotDifference:
          return SpotDifferenceData.fromJson(json);

        case PuzzleType.findCharacter:
        case PuzzleType.findCharacterCombo:
          return FindCharacterData.fromJson(json);

        case PuzzleType.hiddenObject:
          return HiddenObjectData.fromJson(json);
      }
    } on FormatException catch (e) {
      throw PuzzleDataLoadException(
        'Invalid JSON format',
        filePath: assetPath,
        originalError: e,
      );
    } catch (e) {
      throw PuzzleDataLoadException(
        'Failed to parse puzzle data',
        filePath: assetPath,
        originalError: e,
      );
    }
  }

  /// Load spot difference puzzle data
  static Future<SpotDifferenceData> loadSpotDifferenceData(
    String assetPath,
  ) async {
    final data = await loadPuzzleData(assetPath);
    if (data is! SpotDifferenceData) {
      throw PuzzleDataLoadException(
        'Expected spot_difference puzzle, got ${data.runtimeType}',
        filePath: assetPath,
      );
    }
    return data;
  }

  /// Load find character puzzle data
  static Future<FindCharacterData> loadFindCharacterData(
    String assetPath,
  ) async {
    final data = await loadPuzzleData(assetPath);
    if (data is! FindCharacterData) {
      throw PuzzleDataLoadException(
        'Expected find_character puzzle, got ${data.runtimeType}',
        filePath: assetPath,
      );
    }
    return data;
  }

  /// Load hidden object puzzle data
  static Future<HiddenObjectData> loadHiddenObjectData(
    String assetPath,
  ) async {
    final data = await loadPuzzleData(assetPath);
    if (data is! HiddenObjectData) {
      throw PuzzleDataLoadException(
        'Expected hidden_object puzzle, got ${data.runtimeType}',
        filePath: assetPath,
      );
    }
    return data;
  }

  /// Build asset path for puzzle data
  ///
  /// Example:
  /// ```dart
  /// final path = DataLoader.getPuzzleDataPath(
  ///   gameId: 'jm_travel',
  ///   stageId: 'japan',
  ///   subStageId: 'sub1',
  /// );
  /// // Returns: 'assets/jm_travel/data/japan/sub1.json'
  /// ```
  static String getPuzzleDataPath({
    required String gameId,
    required String stageId,
    required String subStageId,
  }) {
    return 'assets/$gameId/data/$stageId/$subStageId.json';
  }

  /// Validate puzzle data structure
  ///
  /// Performs basic validation of required fields.
  /// Throws PuzzleDataLoadException if validation fails.
  static void validatePuzzleData(Map<String, dynamic> json) {
    final requiredFields = [
      'sub_stage_id',
      'stage_id',
      'game_id',
      'puzzle_type',
      'difficulty',
      'images',
      'image_dimensions',
    ];

    for (final field in requiredFields) {
      if (!json.containsKey(field)) {
        throw PuzzleDataLoadException('Missing required field: $field');
      }
    }

    // Validate image_dimensions
    final imageDims = json['image_dimensions'];
    if (imageDims is! Map) {
      throw PuzzleDataLoadException('image_dimensions must be an object');
    }
    if (!imageDims.containsKey('width') || !imageDims.containsKey('height')) {
      throw PuzzleDataLoadException(
        'image_dimensions must have width and height',
      );
    }

    // Validate puzzle-type-specific fields
    final puzzleType = json['puzzle_type'] as String;
    switch (puzzleType) {
      case 'spot_difference':
        if (!json.containsKey('answers')) {
          throw PuzzleDataLoadException('spot_difference requires answers');
        }
        break;

      case 'find_character':
      case 'find_character_combo':
        if (!json.containsKey('character')) {
          throw PuzzleDataLoadException('find_character requires character');
        }
        break;

      case 'hidden_object':
        if (!json.containsKey('items')) {
          throw PuzzleDataLoadException('hidden_object requires items');
        }
        break;
    }
  }
}
