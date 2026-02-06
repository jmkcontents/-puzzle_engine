/// Image dimensions model
/// Agent B: Flutter Core Models

class ImageDimensions {
  final int width;
  final int height;

  const ImageDimensions({
    required this.width,
    required this.height,
  });

  factory ImageDimensions.fromJson(Map<String, dynamic> json) {
    return ImageDimensions(
      width: json['width'] as int,
      height: json['height'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'width': width,
      'height': height,
    };
  }

  /// Get aspect ratio (width / height)
  double get aspectRatio => width / height;

  /// Check if portrait orientation
  bool get isPortrait => height > width;

  /// Check if landscape orientation
  bool get isLandscape => width > height;

  /// Check if square
  bool get isSquare => width == height;

  @override
  String toString() => 'ImageDimensions(${width}x$height)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ImageDimensions &&
        other.width == width &&
        other.height == height;
  }

  @override
  int get hashCode => Object.hash(width, height);
}
