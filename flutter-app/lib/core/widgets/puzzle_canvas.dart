/// Puzzle Canvas Widget
/// Interactive viewer with zoom and pan for puzzle images
/// Agent B: Flutter Core Widgets

import 'package:flutter/material.dart';

/// Puzzle canvas with zoom/pan capabilities
///
/// Wraps InteractiveViewer with puzzle-specific configuration.
class PuzzleCanvas extends StatefulWidget {
  /// Image widget to display (use Image.asset or custom widget)
  final Widget child;

  /// Minimum scale (default: 1.0)
  final double minScale;

  /// Maximum scale (default: 4.0)
  final double maxScale;

  /// Initial scale (default: 1.0)
  final double initialScale;

  /// Callback when user taps on canvas
  ///
  /// Returns tap position in local coordinates (relative to image).
  /// You need to convert these to original image coordinates using scale factors.
  final void Function(Offset localPosition)? onTap;

  /// Background color
  final Color backgroundColor;

  /// Whether to clip to bounds
  final bool clipBehavior;

  const PuzzleCanvas({
    Key? key,
    required this.child,
    this.minScale = 1.0,
    this.maxScale = 4.0,
    this.initialScale = 1.0,
    this.onTap,
    this.backgroundColor = Colors.black,
    this.clipBehavior = true,
  }) : super(key: key);

  @override
  State<PuzzleCanvas> createState() => _PuzzleCanvasState();
}

class _PuzzleCanvasState extends State<PuzzleCanvas> {
  final TransformationController _transformationController =
      TransformationController();

  @override
  void initState() {
    super.initState();
    // Set initial scale if not 1.0
    if (widget.initialScale != 1.0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _transformationController.value = Matrix4.identity()
          ..scale(widget.initialScale);
      });
    }
  }

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  void _handleTap(TapUpDetails details) {
    if (widget.onTap == null) return;

    // Get tap position in local coordinates
    final RenderBox renderBox = context.findRenderObject() as RenderBox;
    final localPosition = renderBox.globalToLocal(details.globalPosition);

    // Get current transformation matrix
    final matrix = _transformationController.value;

    // Invert the transformation to get position in image coordinates
    final inverse = Matrix4.inverted(matrix);
    final transformedPosition = MatrixUtils.transformPoint(
      inverse,
      localPosition,
    );

    widget.onTap!(transformedPosition);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: widget.backgroundColor,
      child: GestureDetector(
        onTapUp: _handleTap,
        child: InteractiveViewer(
          transformationController: _transformationController,
          minScale: widget.minScale,
          maxScale: widget.maxScale,
          clipBehavior: widget.clipBehavior ? Clip.hardEdge : Clip.none,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Puzzle canvas builder that handles image loading
///
/// Automatically loads image and provides correct dimensions.
class PuzzleCanvasBuilder extends StatelessWidget {
  /// Image asset path
  final String imagePath;

  /// Canvas configuration
  final double minScale;
  final double maxScale;
  final double initialScale;

  /// Callback when user taps
  ///
  /// Receives tap position already transformed to image coordinates.
  final void Function(Offset imagePosition)? onTap;

  /// Loading widget
  final Widget? loadingWidget;

  /// Error widget builder
  final Widget Function(Object error)? errorBuilder;

  const PuzzleCanvasBuilder({
    Key? key,
    required this.imagePath,
    this.minScale = 1.0,
    this.maxScale = 4.0,
    this.initialScale = 1.0,
    this.onTap,
    this.loadingWidget,
    this.errorBuilder,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      // Preload image for better performance
      future: precacheImage(AssetImage(imagePath), context),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return errorBuilder?.call(snapshot.error!) ??
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 48, color: Colors.red),
                    const SizedBox(height: 16),
                    Text('Failed to load image\n${snapshot.error}'),
                  ],
                ),
              );
        }

        if (snapshot.connectionState != ConnectionState.done) {
          return loadingWidget ??
              const Center(child: CircularProgressIndicator());
        }

        return PuzzleCanvas(
          minScale: minScale,
          maxScale: maxScale,
          initialScale: initialScale,
          onTap: onTap,
          child: Image.asset(
            imagePath,
            fit: BoxFit.contain,
          ),
        );
      },
    );
  }
}
