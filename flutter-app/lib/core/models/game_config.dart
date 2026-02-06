/// Game configuration model
/// Parses game.json according to interface contract section 3.1

class GameConfig {
  final String gameId;
  final String gameName;
  final String version;
  final CharacterInfo character;
  final List<StageInfo> stages;

  GameConfig({
    required this.gameId,
    required this.gameName,
    required this.version,
    required this.character,
    required this.stages,
  });

  factory GameConfig.fromJson(Map<String, dynamic> json) {
    return GameConfig(
      gameId: json['game_id'] as String,
      gameName: json['game_name'] as String,
      version: json['version'] as String,
      character: CharacterInfo.fromJson(json['character'] as Map<String, dynamic>),
      stages: (json['stages'] as List)
          .map((stage) => StageInfo.fromJson(stage as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'game_id': gameId,
      'game_name': gameName,
      'version': version,
      'character': character.toJson(),
      'stages': stages.map((s) => s.toJson()).toList(),
    };
  }

  /// Find stage by ID
  StageInfo? getStage(String stageId) {
    try {
      return stages.firstWhere((s) => s.stageId == stageId);
    } catch (e) {
      return null;
    }
  }

  /// Get stages in order
  List<StageInfo> get stagesInOrder {
    final sorted = List<StageInfo>.from(stages);
    sorted.sort((a, b) => a.order.compareTo(b.order));
    return sorted;
  }
}

class CharacterInfo {
  final String name;
  final String description;

  CharacterInfo({
    required this.name,
    required this.description,
  });

  factory CharacterInfo.fromJson(Map<String, dynamic> json) {
    return CharacterInfo(
      name: json['name'] as String,
      description: json['description'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
    };
  }
}

class StageInfo {
  final String stageId;
  final String stageName;
  final int order;
  final UnlockType unlockType;
  final String thumbnail;
  final String introImage;
  final String introText;
  final List<String> subStages;

  StageInfo({
    required this.stageId,
    required this.stageName,
    required this.order,
    required this.unlockType,
    required this.thumbnail,
    required this.introImage,
    required this.introText,
    required this.subStages,
  });

  factory StageInfo.fromJson(Map<String, dynamic> json) {
    return StageInfo(
      stageId: json['stage_id'] as String,
      stageName: json['stage_name'] as String,
      order: json['order'] as int,
      unlockType: UnlockType.fromString(json['unlock_type'] as String),
      thumbnail: json['thumbnail'] as String,
      introImage: json['intro_image'] as String,
      introText: json['intro_text'] as String,
      subStages: (json['sub_stages'] as List).map((s) => s as String).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'stage_id': stageId,
      'stage_name': stageName,
      'order': order,
      'unlock_type': unlockType.value,
      'thumbnail': thumbnail,
      'intro_image': introImage,
      'intro_text': introText,
      'sub_stages': subStages,
    };
  }
}

enum UnlockType {
  free,
  adReward,
  iap,
  prevClear;

  String get value {
    switch (this) {
      case UnlockType.free:
        return 'free';
      case UnlockType.adReward:
        return 'ad_reward';
      case UnlockType.iap:
        return 'iap';
      case UnlockType.prevClear:
        return 'prev_clear';
    }
  }

  static UnlockType fromString(String value) {
    switch (value) {
      case 'free':
        return UnlockType.free;
      case 'ad_reward':
        return UnlockType.adReward;
      case 'iap':
        return UnlockType.iap;
      case 'prev_clear':
        return UnlockType.prevClear;
      default:
        throw ArgumentError('Invalid unlock type: $value');
    }
  }
}
