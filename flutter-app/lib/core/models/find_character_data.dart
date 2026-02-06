/// Find the Character puzzle data model
/// Matches JSON schema from development_plan.md
/// Agent B: Flutter Core Models

import 'region.dart';
import 'image_dimensions.dart';
import 'puzzle_type.dart';
import 'hint.dart';

class CharacterInfo {
  final String name;
  final String? variant; // e.g., "disguised_japan" for boss stages
  final Region region;
  final int hitRadius;

  const CharacterInfo({
    required this.name,
    this.variant,
    required this.region,
    required this.hitRadius,
  });

  factory CharacterInfo.fromJson(Map<String, dynamic> json) {
    return CharacterInfo(
      name: json['name'] as String,
      variant: json['variant'] as String?,
      region: Region.fromJson(json['region'] as Map<String, dynamic>),
      hitRadius: json['hit_radius'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      if (variant != null) 'variant': variant,
      'region': region.toJson(),
      'hit_radius': hitRadius,
    };
  }
}

class DecoyInfo {
  final int id;
  final String description;
  final Region region;

  const DecoyInfo({
    required this.id,
    required this.description,
    required this.region,
  });

  factory DecoyInfo.fromJson(Map<String, dynamic> json) {
    return DecoyInfo(
      id: json['id'] as int,
      description: json['description'] as String,
      region: Region.fromJson(json['region'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'description': description,
      'region': region.toJson(),
    };
  }
}

class ZoomConfig {
  final double minScale;
  final double maxScale;
  final double initialScale;

  const ZoomConfig({
    required this.minScale,
    required this.maxScale,
    required this.initialScale,
  });

  factory ZoomConfig.fromJson(Map<String, dynamic> json) {
    return ZoomConfig(
      minScale: (json['min_scale'] as num).toDouble(),
      maxScale: (json['max_scale'] as num).toDouble(),
      initialScale: (json['initial_scale'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'min_scale': minScale,
      'max_scale': maxScale,
      'initial_scale': initialScale,
    };
  }
}

class FindCharacterData {
  final String subStageId;
  final String stageId;
  final String gameId;
  final PuzzleType puzzleType;
  final Difficulty difficulty;
  final int? timeLimitSeconds;
  final String sceneImagePath;
  final ImageDimensions imageDimensions;
  final CharacterInfo character;
  final List<DecoyInfo> decoys;
  final ZoomConfig zoom;
  final List<Hint> hints;

  const FindCharacterData({
    required this.subStageId,
    required this.stageId,
    required this.gameId,
    required this.puzzleType,
    required this.difficulty,
    this.timeLimitSeconds,
    required this.sceneImagePath,
    required this.imageDimensions,
    required this.character,
    required this.decoys,
    required this.zoom,
    required this.hints,
  });

  factory FindCharacterData.fromJson(Map<String, dynamic> json) {
    return FindCharacterData(
      subStageId: json['sub_stage_id'] as String,
      stageId: json['stage_id'] as String,
      gameId: json['game_id'] as String,
      puzzleType: PuzzleType.fromString(json['puzzle_type'] as String),
      difficulty: Difficulty.fromString(json['difficulty'] as String),
      timeLimitSeconds: json['time_limit_seconds'] as int?,
      sceneImagePath: json['images']['scene'] as String,
      imageDimensions: ImageDimensions.fromJson(
        json['image_dimensions'] as Map<String, dynamic>,
      ),
      character: CharacterInfo.fromJson(json['character'] as Map<String, dynamic>),
      decoys: (json['decoys'] as List)
          .map((e) => DecoyInfo.fromJson(e as Map<String, dynamic>))
          .toList(),
      zoom: ZoomConfig.fromJson(json['zoom'] as Map<String, dynamic>),
      hints: (json['hints'] as List)
          .map((e) => Hint.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  /// Check if has time limit
  bool get hasTimeLimit => timeLimitSeconds != null;

  /// Get number of decoys
  int get decoyCount => decoys.length;

  @override
  String toString() {
    return 'FindCharacterData(subStage: $subStageId, character: ${character.name})';
  }
}
