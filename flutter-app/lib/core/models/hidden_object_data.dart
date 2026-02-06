/// Hidden Object puzzle data model
/// Matches JSON schema from development_plan.md
/// Agent B: Flutter Core Models

import 'region.dart';
import 'image_dimensions.dart';
import 'puzzle_type.dart';
import 'hint.dart';

class HiddenItemInfo {
  final String id;
  final String nameKo;
  final String nameEn;
  final String? icon; // Optional item icon path
  final Region region;
  final int hitRadius;

  const HiddenItemInfo({
    required this.id,
    required this.nameKo,
    required this.nameEn,
    this.icon,
    required this.region,
    required this.hitRadius,
  });

  factory HiddenItemInfo.fromJson(Map<String, dynamic> json) {
    return HiddenItemInfo(
      id: json['id'] as String,
      nameKo: json['name_ko'] as String,
      nameEn: json['name_en'] as String,
      icon: json['icon'] as String?,
      region: Region.fromJson(json['region'] as Map<String, dynamic>),
      hitRadius: json['hit_radius'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name_ko': nameKo,
      'name_en': nameEn,
      if (icon != null) 'icon': icon,
      'region': region.toJson(),
      'hit_radius': hitRadius,
    };
  }

  /// Get item name for current locale
  String getName(String languageCode) {
    return languageCode == 'ko' ? nameKo : nameEn;
  }

  @override
  String toString() => 'HiddenItemInfo(id: $id, name: $nameEn)';
}

class HiddenObjectData {
  final String subStageId;
  final String stageId;
  final String gameId;
  final PuzzleType puzzleType;
  final Difficulty difficulty;
  final int? timeLimitSeconds;
  final String sceneImagePath;
  final ImageDimensions imageDimensions;
  final List<HiddenItemInfo> items;
  final List<Hint> hints;

  const HiddenObjectData({
    required this.subStageId,
    required this.stageId,
    required this.gameId,
    required this.puzzleType,
    required this.difficulty,
    this.timeLimitSeconds,
    required this.sceneImagePath,
    required this.imageDimensions,
    required this.items,
    required this.hints,
  });

  factory HiddenObjectData.fromJson(Map<String, dynamic> json) {
    return HiddenObjectData(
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
      items: (json['items'] as List)
          .map((e) => HiddenItemInfo.fromJson(e as Map<String, dynamic>))
          .toList(),
      hints: (json['hints'] as List)
          .map((e) => Hint.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  /// Get total number of items to find
  int get totalItems => items.length;

  /// Check if has time limit
  bool get hasTimeLimit => timeLimitSeconds != null;

  /// Get item by ID
  HiddenItemInfo? getItemById(String id) {
    try {
      return items.firstWhere((item) => item.id == id);
    } catch (e) {
      return null;
    }
  }

  @override
  String toString() {
    return 'HiddenObjectData(subStage: $subStageId, items: $totalItems)';
  }
}
