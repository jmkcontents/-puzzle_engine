/// Hint service with ad integration support
import '../models/region.dart';
import '../models/hint.dart';

class HintService {
  int _hintsUsed = 0;
  final List<Hint> _hints;
  final List<Region> _answerRegions;
  int _currentHintIndex = 0;

  HintService({
    required List<Hint> hints,
    required List<Region> answerRegions,
  })  : _hints = hints,
        _answerRegions = answerRegions;

  /// Get number of hints used
  int get hintsUsed => _hintsUsed;

  /// Get total available hints
  int get totalHints => _hints.length + _answerRegions.length;

  /// Check if hints are available
  bool get hasHintsAvailable => _currentHintIndex < totalHints;

  /// Get next hint (returns text hint or region to highlight)
  /// Returns null if no hints available
  HintResult? getNextHint() {
    if (!hasHintsAvailable) return null;

    _hintsUsed++;

    // First show text hints if available
    if (_currentHintIndex < _hints.length) {
      final hint = _hints[_currentHintIndex];
      _currentHintIndex++;
      return HintResult(
        type: HintType.text,
        text: hint.textKo, // TODO: Use locale for en/ko
        region: null,
      );
    }

    // Then show region highlights
    final regionIndex = _currentHintIndex - _hints.length;
    if (regionIndex < _answerRegions.length) {
      final region = _answerRegions[regionIndex];
      _currentHintIndex++;
      return HintResult(
        type: HintType.region,
        text: null,
        region: region,
      );
    }

    return null;
  }

  /// Reset hint counter
  void reset() {
    _hintsUsed = 0;
    _currentHintIndex = 0;
  }
}

/// Result from hint service
class HintResult {
  final HintType type;
  final String? text;
  final Region? region;

  HintResult({
    required this.type,
    this.text,
    this.region,
  });
}

enum HintType {
  text, // Text hint to display
  region, // Region to highlight
}
