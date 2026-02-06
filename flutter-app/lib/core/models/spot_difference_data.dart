/// Spot the Difference puzzle data model
/// Matches JSON schema from development_plan.md
/// Agent B: Flutter Core Models

import 'region.dart';
import 'image_dimensions.dart';
import 'puzzle_type.dart';
import 'hint.dart';

class SpotDifferenceAnswer {
  final int id;
  final Region region;
  final int hitRadius;
  final String type; // color_shift, removed, added, mirror, shift
  final String descriptionKo;
  final String descriptionEn;

  const SpotDifferenceAnswer({
    required this.id,
    required this.region,
    required this.hitRadius,
    required this.type,
    required this.descriptionKo,
    required this.descriptionEn,
  });

  factory SpotDifferenceAnswer.fromJson(Map<String, dynamic> json) {
    return SpotDifferenceAnswer(
      id: json['id'] as int,
      region: Region.fromJson(json['region'] as Map<String, dynamic>),
      hitRadius: json['hit_radius'] as int,
      type: json['type'] as String,
      descriptionKo: json['description_ko'] as String,
      descriptionEn: json['description_en'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'region': region.toJson(),
      'hit_radius': hitRadius,
      'type': type,
      'description_ko': descriptionKo,
      'description_en': descriptionEn,
    };
  }

  String getDescription(String languageCode) {
    return languageCode == 'ko' ? descriptionKo : descriptionEn;
  }
}

class SpotDifferenceData {
  final String subStageId;
  final String stageId;
  final String gameId;
  final PuzzleType puzzleType;
  final Difficulty difficulty;
  final int? timeLimitSeconds;
  final String originalImagePath;
  final String modifiedImagePath;
  final ImageDimensions imageDimensions;
  final List<SpotDifferenceAnswer> answers;
  final List<Hint> hints;

  const SpotDifferenceData({
    required this.subStageId,
    required this.stageId,
    required this.gameId,
    required this.puzzleType,
    required this.difficulty,
    this.timeLimitSeconds,
    required this.originalImagePath,
    required this.modifiedImagePath,
    required this.imageDimensions,
    required this.answers,
    required this.hints,
  });

  factory SpotDifferenceData.fromJson(Map<String, dynamic> json) {
    return SpotDifferenceData(
      subStageId: json['sub_stage_id'] as String,
      stageId: json['stage_id'] as String,
      gameId: json['game_id'] as String,
      puzzleType: PuzzleType.fromString(json['puzzle_type'] as String),
      difficulty: Difficulty.fromString(json['difficulty'] as String),
      timeLimitSeconds: json['time_limit_seconds'] as int?,
      originalImagePath: json['images']['original'] as String,
      modifiedImagePath: json['images']['modified'] as String,
      imageDimensions: ImageDimensions.fromJson(
        json['image_dimensions'] as Map<String, dynamic>,
      ),
      answers: (json['answers'] as List)
          .map((e) => SpotDifferenceAnswer.fromJson(e as Map<String, dynamic>))
          .toList(),
      hints: (json['hints'] as List)
          .map((e) => Hint.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  /// Get total number of differences to find
  int get totalDifferences => answers.length;

  /// Check if has time limit
  bool get hasTimeLimit => timeLimitSeconds != null;

  @override
  String toString() {
    return 'SpotDifferenceData(subStage: $subStageId, differences: $totalDifferences)';
  }
}
