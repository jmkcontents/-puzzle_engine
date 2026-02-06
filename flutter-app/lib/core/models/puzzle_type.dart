/// Puzzle type enumeration
/// Matches interface contract from development_plan.md
/// Agent B: Flutter Core Models

enum PuzzleType {
  spotDifference('spot_difference'),
  findCharacter('find_character'),
  hiddenObject('hidden_object'),
  findCharacterCombo('find_character_combo');

  final String value;
  const PuzzleType(this.value);

  /// Parse from JSON string
  static PuzzleType fromString(String value) {
    switch (value) {
      case 'spot_difference':
        return PuzzleType.spotDifference;
      case 'find_character':
        return PuzzleType.findCharacter;
      case 'hidden_object':
        return PuzzleType.hiddenObject;
      case 'find_character_combo':
        return PuzzleType.findCharacterCombo;
      default:
        throw ArgumentError('Unknown puzzle type: $value');
    }
  }

  /// Convert to JSON string
  String toJson() => value;

  @override
  String toString() => value;
}

enum Difficulty {
  easy('easy'),
  normal('normal'),
  hard('hard');

  final String value;
  const Difficulty(this.value);

  static Difficulty fromString(String value) {
    switch (value) {
      case 'easy':
        return Difficulty.easy;
      case 'normal':
        return Difficulty.normal;
      case 'hard':
        return Difficulty.hard;
      default:
        throw ArgumentError('Unknown difficulty: $value');
    }
  }

  String toJson() => value;

  @override
  String toString() => value;
}
