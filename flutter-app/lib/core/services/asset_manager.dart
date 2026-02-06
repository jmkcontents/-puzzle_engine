/// Asset Manager Service
/// Manages image loading and caching
/// Agent B: Flutter Core Services

import 'dart:ui' as ui;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Exception thrown when asset loading fails
class AssetLoadException implements Exception {
  final String message;
  final String? assetPath;
  final dynamic originalError;

  AssetLoadException(
    this.message, {
    this.assetPath,
    this.originalError,
  });

  @override
  String toString() {
    final buffer = StringBuffer('AssetLoadException: $message');
    if (assetPath != null) buffer.write(' (asset: $assetPath)');
    if (originalError != null) buffer.write('\nCaused by: $originalError');
    return buffer.toString();
  }
}

/// Asset manager for loading and caching images
class AssetManager {
  /// Cache of loaded images
  static final Map<String, ui.Image> _imageCache = {};

  /// Load image from assets
  ///
  /// Returns cached image if available, otherwise loads from bundle.
  ///
  /// Example:
  /// ```dart
  /// final image = await AssetManager.loadImage(
  ///   'assets/jm_travel/images/japan/sub1_findchar.webp'
  /// );
  /// ```
  static Future<ui.Image> loadImage(String assetPath) async {
    // Check cache first
    if (_imageCache.containsKey(assetPath)) {
      return _imageCache[assetPath]!;
    }

    try {
      // Load image data
      final ByteData data = await rootBundle.load(assetPath);

      // Decode image
      final ui.Codec codec = await ui.instantiateImageCodec(
        data.buffer.asUint8List(),
      );

      final ui.FrameInfo frame = await codec.getNextFrame();
      final ui.Image image = frame.image;

      // Cache the image
      _imageCache[assetPath] = image;

      return image;
    } on FlutterError catch (e) {
      throw AssetLoadException(
        'Asset not found or cannot be loaded',
        assetPath: assetPath,
        originalError: e,
      );
    } catch (e) {
      throw AssetLoadException(
        'Failed to decode image',
        assetPath: assetPath,
        originalError: e,
      );
    }
  }

  /// Preload image from assets
  ///
  /// Loads and caches image without returning it.
  /// Useful for preloading before showing UI.
  static Future<void> preloadImage(String assetPath) async {
    await loadImage(assetPath);
  }

  /// Preload multiple images
  ///
  /// Loads all images concurrently.
  static Future<void> preloadImages(List<String> assetPaths) async {
    await Future.wait(assetPaths.map((path) => preloadImage(path)));
  }

  /// Get ImageProvider for an asset
  ///
  /// Use this with Flutter Image widgets.
  ///
  /// Example:
  /// ```dart
  /// Image(
  ///   image: AssetManager.getImageProvider(
  ///     'assets/jm_travel/images/japan/sub1.webp'
  ///   ),
  /// )
  /// ```
  static ImageProvider getImageProvider(String assetPath) {
    return AssetImage(assetPath);
  }

  /// Check if image is cached
  static bool isCached(String assetPath) {
    return _imageCache.containsKey(assetPath);
  }

  /// Clear specific image from cache
  static void clearImage(String assetPath) {
    _imageCache.remove(assetPath);
  }

  /// Clear all cached images
  static void clearAll() {
    _imageCache.clear();
  }

  /// Get cache size (number of images)
  static int get cacheSize => _imageCache.length;

  /// Build asset path for puzzle image
  ///
  /// Example:
  /// ```dart
  /// final path = AssetManager.getPuzzleImagePath(
  ///   gameId: 'jm_travel',
  ///   stageId: 'japan',
  ///   fileName: 'sub1_findchar.webp',
  /// );
  /// // Returns: 'assets/jm_travel/images/japan/sub1_findchar.webp'
  /// ```
  static String getPuzzleImagePath({
    required String gameId,
    required String stageId,
    required String fileName,
  }) {
    return 'assets/$gameId/images/$stageId/$fileName';
  }

  /// Get actual dimensions of a loaded image
  static Size? getImageSize(String assetPath) {
    final image = _imageCache[assetPath];
    if (image == null) return null;
    return Size(image.width.toDouble(), image.height.toDouble());
  }
}
