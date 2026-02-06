/// Region model with hit detection
/// Represents a rectangular region with coordinate-based hit testing
/// Agent B: Flutter Core Models

import 'dart:math' as math;
import 'package:flutter/material.dart';

class Region {
  /// Top-left X coordinate in pixels (original image dimensions)
  final int x;

  /// Top-left Y coordinate in pixels (original image dimensions)
  final int y;

  /// Width in pixels
  final int w;

  /// Height in pixels
  final int h;

  const Region({
    required this.x,
    required this.y,
    required this.w,
    required this.h,
  });

  /// Create from JSON
  factory Region.fromJson(Map<String, dynamic> json) {
    return Region(
      x: json['x'] as int,
      y: json['y'] as int,
      w: json['w'] as int,
      h: json['h'] as int,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'x': x,
      'y': y,
      'w': w,
      'h': h,
    };
  }

  /// Get center point of region
  Offset get center => Offset(
        x + w / 2,
        y + h / 2,
      );

  /// Convert to Rect
  Rect toRect() {
    return Rect.fromLTWH(
      x.toDouble(),
      y.toDouble(),
      w.toDouble(),
      h.toDouble(),
    );
  }

  /// Scale region to display coordinates
  ///
  /// Use this to convert from original image pixel coordinates
  /// to display coordinates based on rendered image size.
  ///
  /// Example:
  /// ```dart
  /// final displayRegion = region.scale(
  ///   scaleX: displayWidth / originalWidth,
  ///   scaleY: displayHeight / originalHeight,
  /// );
  /// ```
  Region scale({required double scaleX, required double scaleY}) {
    return Region(
      x: (x * scaleX).round(),
      y: (y * scaleY).round(),
      w: (w * scaleX).round(),
      h: (h * scaleY).round(),
    );
  }

  /// Get scaled Rect for display
  Rect toScaledRect({required double scaleX, required double scaleY}) {
    return Rect.fromLTWH(
      x * scaleX,
      y * scaleY,
      w * scaleX,
      h * scaleY,
    );
  }

  /// Test if a point hits this region (rectangle test)
  bool containsPoint(Offset point) {
    return point.dx >= x &&
        point.dx <= x + w &&
        point.dy >= y &&
        point.dy <= y + h;
  }

  /// Test if a point hits this region with circular hit radius
  ///
  /// Uses distance from region center for more forgiving touch detection.
  /// Recommended for mobile touch targets.
  ///
  /// Args:
  ///   point: Touch point in same coordinate space as region
  ///   hitRadius: Hit detection radius in pixels (typically 30-50)
  bool containsPointWithRadius(Offset point, double hitRadius) {
    final centerX = x + w / 2;
    final centerY = y + h / 2;
    final dx = point.dx - centerX;
    final dy = point.dy - centerY;
    final distance = math.sqrt(dx * dx + dy * dy);

    return distance <= hitRadius;
  }

  /// Test if a point hits this region (rectangle OR circle)
  ///
  /// Uses rectangle test first, then circular radius test.
  /// This provides generous hit detection for small targets.
  bool hits(Offset point, {double hitRadius = 0}) {
    if (hitRadius <= 0) {
      return containsPoint(point);
    }

    // Try rectangle first (exact hit)
    if (containsPoint(point)) {
      return true;
    }

    // Then try circular radius (generous hit)
    return containsPointWithRadius(point, hitRadius);
  }

  @override
  String toString() {
    return 'Region(x: $x, y: $y, w: $w, h: $h)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Region &&
        other.x == x &&
        other.y == y &&
        other.w == w &&
        other.h == h;
  }

  @override
  int get hashCode => Object.hash(x, y, w, h);

  /// Create a copy with optional field changes
  Region copyWith({
    int? x,
    int? y,
    int? w,
    int? h,
  }) {
    return Region(
      x: x ?? this.x,
      y: y ?? this.y,
      w: w ?? this.w,
      h: h ?? this.h,
    );
  }
}
