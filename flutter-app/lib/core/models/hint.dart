/// Hint model
/// Agent B: Flutter Core Models

class Hint {
  final int? answerId;
  final String? itemId;
  final String textKo;
  final String textEn;

  const Hint({
    this.answerId,
    this.itemId,
    required this.textKo,
    required this.textEn,
  });

  factory Hint.fromJson(Map<String, dynamic> json) {
    return Hint(
      answerId: json['answer_id'] as int?,
      itemId: json['item_id'] as String?,
      textKo: json['text_ko'] as String,
      textEn: json['text_en'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (answerId != null) 'answer_id': answerId,
      if (itemId != null) 'item_id': itemId,
      'text_ko': textKo,
      'text_en': textEn,
    };
  }

  /// Get hint text for current locale
  String getText(String languageCode) {
    return languageCode == 'ko' ? textKo : textEn;
  }

  @override
  String toString() => 'Hint(answerId: $answerId, itemId: $itemId)';
}
