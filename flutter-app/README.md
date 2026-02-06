# Picture Puzzle Game Engine - Flutter App

Agent B: Flutter App (iOS/Android) with reusable puzzle engines.

## Overview

Cross-platform puzzle game app with three puzzle types:
- **Spot the Difference**: Find differences between two images
- **Find the Character**: Where's Waldo style character finding
- **Hidden Object**: Find hidden items in cluttered scenes

## Quick Start

### Installation

```bash
# Install dependencies
flutter pub get

# Run on device/simulator
flutter run

# Run on specific device
flutter devices  # List devices
flutter run -d <device-id>
```

### Running Tests

```bash
# Run all tests
flutter test

# Run specific test
flutter test test/engine_integration_test.dart

# Run with coverage
flutter test --coverage
```

## Project Structure

```
lib/
├── core/                     # Reusable puzzle engine
│   ├── engine/               # Puzzle engines (3 types)
│   │   ├── puzzle_engine.dart              # Abstract base
│   │   ├── spot_difference_engine.dart     # Spot diff logic
│   │   ├── find_character_engine.dart      # Where's Waldo
│   │   └── hidden_object_engine.dart       # Hidden object
│   ├── models/               # Data models (JSON schemas)
│   │   ├── region.dart                     # Hit detection
│   │   ├── spot_difference_data.dart
│   │   ├── find_character_data.dart
│   │   ├── hidden_object_data.dart
│   │   ├── puzzle_type.dart
│   │   ├── difficulty.dart
│   │   └── hint.dart
│   ├── services/             # Services
│   │   ├── data_loader.dart              # JSON parsing
│   │   └── asset_manager.dart            # Image loading/caching
│   └── widgets/              # Reusable UI
│       └── puzzle_canvas.dart            # Zoom/pan viewer
├── games/jm_travel/          # Game-specific code
│   ├── screens/              # 6 main screens (TODO)
│   ├── widgets/              # Game widgets (TODO)
│   └── theme/                # Colors, fonts (TODO)
└── main.dart

assets/jm_travel/             # Game assets from Agent A
├── game.json                 # Game metadata
├── images/{stage_id}/        # Puzzle images
├── data/{stage_id}/          # Puzzle JSON
└── ui/                       # UI assets
```

## Core Components

### 1. Puzzle Engines

Abstract base class with three implementations.

#### PuzzleEngine (Abstract)

```dart
abstract class PuzzleEngine {
  void initialize(Map<String, dynamic> puzzleData);
  bool handleTouch(double x, double y);
  bool isCompleted();
  double getProgress();  // 0.0 to 1.0
  void dispose();
}
```

#### SpotDifferenceEngine

Find differences between two images.

```dart
// Example usage
final engine = SpotDifferenceEngine();
engine.initialize(jsonData);
engine.setScale(
  displayWidth / originalWidth,
  displayHeight / originalHeight,
);

// Handle touch
if (engine.handleTouch(tapX, tapY)) {
  // Found a difference!
  print('Progress: ${engine.getProgress()}');
}

if (engine.isCompleted()) {
  // All differences found!
}
```

**Features:**
- Track found/unfound answers
- Progress calculation (foundCount / totalCount)
- Hit detection with configurable radius (30-50px)
- Coordinate scaling (display ↔ original)

#### FindCharacterEngine

Where's Waldo style character finding.

```dart
// Example usage
final engine = FindCharacterEngine();
engine.initialize(jsonData);
engine.setScale(scaleX, scaleY);

// Handle touch
if (engine.handleTouch(tapX, tapY)) {
  // Found character!
} else {
  // Missed or hit decoy
}
```

**Features:**
- Character + decoy detection
- Zoom configuration support
- Binary completion (found or not found)
- Decoy hit detection (returns false)

#### HiddenObjectEngine

Find multiple hidden items.

```dart
// Example usage
final engine = HiddenObjectEngine();
engine.initialize(jsonData);
engine.setScale(scaleX, scaleY);

// Handle touch
if (engine.handleTouch(tapX, tapY)) {
  final foundItems = engine.foundItemIds;
  print('Found ${foundItems.length} items');
}

// Check specific item
if (engine.isItemFound('passport')) {
  // Passport found!
}
```

**Features:**
- Track multiple found items (Set<String>)
- Item-specific hit radii
- Checklist support (getAllItems, foundItemIds)
- Item-specific hints

### 2. Data Models

All models match JSON schemas from `development_plan.md`.

#### Region

Pixel-based coordinates with hit detection.

```dart
final region = Region(x: 120, y: 50, w: 60, h: 70);

// Hit testing
if (region.hits(tapPoint, hitRadius: 40.0)) {
  // Hit!
}

// Scale to display coordinates
final displayRect = region.toScaledRect(
  scaleX: displayWidth / originalWidth,
  scaleY: displayHeight / originalHeight,
);
```

**Features:**
- Pixel-based storage (from original image dimensions)
- Rectangle and circular radius hit testing
- Scale transformation for display coordinates
- Hit radius support (30-50px for mobile touch)

#### SpotDifferenceData

```dart
final data = SpotDifferenceData.fromJson(json);

print('Stage: ${data.stageId}');
print('Differences: ${data.totalDifferences}');
print('Time limit: ${data.timeLimitSeconds}s');

for (final answer in data.answers) {
  print('${answer.id}: ${answer.type} at ${answer.region}');
}
```

#### FindCharacterData

```dart
final data = FindCharacterData.fromJson(json);

print('Character: ${data.character.name}');
print('Decoys: ${data.decoyCount}');
print('Zoom: ${data.zoom.minScale}-${data.zoom.maxScale}x');
```

#### HiddenObjectData

```dart
final data = HiddenObjectData.fromJson(json);

for (final item in data.items) {
  print('${item.id}: ${item.getName('ko')}');
}
```

### 3. Services

#### DataLoader

Load and parse puzzle JSON files.

```dart
// Auto-detect puzzle type
final data = await DataLoader.loadPuzzleData(
  'assets/jm_travel/data/japan/sub1.json'
);

// Type-safe loading
final spotDiffData = await DataLoader.loadSpotDifferenceData(
  'assets/jm_travel/data/japan/sub2.json'
);

// Build asset path
final path = DataLoader.getPuzzleDataPath(
  gameId: 'jm_travel',
  stageId: 'japan',
  subStageId: 'sub1',
);
```

**Features:**
- Automatic puzzle type detection
- Type-safe model creation
- Comprehensive error handling (PuzzleDataLoadException)
- JSON validation before parsing

**Error Handling:**
```dart
try {
  final data = await DataLoader.loadPuzzleData(path);
} on PuzzleDataLoadException catch (e) {
  print('Failed to load: $e');
  print('File: ${e.filePath}');
}
```

#### AssetManager

Image loading and caching.

```dart
// Load image (with caching)
final image = await AssetManager.loadImage(
  'assets/jm_travel/images/japan/sub1_findchar.webp'
);

// Preload multiple images
await AssetManager.preloadImages([
  'assets/jm_travel/images/japan/sub1.webp',
  'assets/jm_travel/images/japan/sub2_original.webp',
  'assets/jm_travel/images/japan/sub2_modified.webp',
]);

// Get ImageProvider for Image widget
Image(
  image: AssetManager.getImageProvider(imagePath),
)

// Cache management
print('Cached images: ${AssetManager.cacheSize}');
AssetManager.clearAll();  // Clear cache
```

**Features:**
- Automatic caching for performance
- Batch preloading support
- ImageProvider wrapper for widgets
- Cache management methods

### 4. Widgets

#### PuzzleCanvas

Interactive zoom/pan viewer.

```dart
// Simple usage
PuzzleCanvas(
  child: Image.asset('assets/puzzle.webp'),
  maxScale: 4.0,
  onTap: (localPosition) {
    // localPosition is in image coordinates
    print('Tapped at: $localPosition');
  },
)

// With automatic loading
PuzzleCanvasBuilder(
  imagePath: 'assets/jm_travel/images/japan/sub1.webp',
  maxScale: 4.0,
  initialScale: 1.0,
  onTap: (imagePosition) {
    // imagePosition already transformed to image coordinates
    final hit = engine.handleTouch(imagePosition.dx, imagePosition.dy);
    if (hit) {
      // Handle success
    }
  },
  loadingWidget: CircularProgressIndicator(),
  errorBuilder: (error) => Text('Error: $error'),
)
```

**Features:**
- InteractiveViewer wrapper
- Automatic coordinate transformation (screen → image)
- Matrix inversion for accurate tap positions
- Loading/error state handling
- Preloading for smooth experience

## Development Workflow

### 1. Load Puzzle Data

```dart
final data = await DataLoader.loadPuzzleData(
  'assets/jm_travel/data/japan/sub1.json'
);
```

### 2. Initialize Engine

```dart
final engine = SpotDifferenceEngine();  // or FindCharacterEngine, etc.
engine.initialize(data.toJson());
```

### 3. Set Up UI with Canvas

```dart
PuzzleCanvasBuilder(
  imagePath: data.sceneImagePath,  // or originalImagePath
  maxScale: 4.0,
  onTap: (imagePos) {
    // Get image dimensions
    final imageWidth = data.imageDimensions.width;
    final imageHeight = data.imageDimensions.height;

    // Engine already expects image coordinates
    final hit = engine.handleTouch(imagePos.dx, imagePos.dy);

    if (hit) {
      setState(() {
        // Update UI
      });

      if (engine.isCompleted()) {
        // Show completion dialog
      }
    }
  },
)
```

### 4. Display Progress

```dart
// For spot difference and hidden object
Text('Progress: ${engine.foundCount}/${engine.totalCount}');
LinearProgressIndicator(value: engine.getProgress());

// For find character
if (engine.isCompleted()) {
  Text('Character Found!');
}
```

## Testing

### Unit Tests

```bash
flutter test test/engine_integration_test.dart
```

**Test Coverage:**
- ✅ SpotDifferenceEngine: JSON parsing, hit detection, progress
- ✅ FindCharacterEngine: Character finding, decoy rejection
- ✅ HiddenObjectEngine: Multi-item finding, progress
- ✅ All 3 tests passing with real JSON data

### Manual Testing

1. Add test assets to `assets/jm_travel/`
2. Update `pubspec.yaml`:
   ```yaml
   flutter:
     assets:
       - assets/jm_travel/images/japan/
       - assets/jm_travel/data/japan/
   ```
3. Run app: `flutter run`

## Coordinate System

**CRITICAL**: All coordinates use pixel values from original image dimensions.

```dart
// JSON stores original pixel coordinates
{
  "region": {"x": 120, "y": 50, "w": 60, "h": 70},
  "image_dimensions": {"width": 1024, "height": 1366}
}

// Flutter converts to display coordinates
final scaleX = displayWidth / originalWidth;
final scaleY = displayHeight / originalHeight;

// Hit detection uses original coordinates
final tapInOriginalCoords = Offset(
  tapX / scaleX,
  tapY / scaleY,
);

// PuzzleCanvas handles this automatically!
```

## Integration with Agent A

1. **Agent A** generates puzzle assets:
   ```bash
   cd puzzle-content-pipeline
   python pipeline.py process --stage-id japan --type spot_diff \
     --sub-stage sub1 --scene bg.jpg
   ```

2. **Copy output** to Flutter assets:
   ```bash
   cp -r puzzle-content-pipeline/output/jm_travel/* flutter-app/assets/jm_travel/
   ```

3. **Load in Flutter**:
   ```dart
   final data = await DataLoader.loadPuzzleData(
     'assets/jm_travel/data/japan/sub1.json'
   );
   ```

## Performance Tips

1. **Preload Images**: Use `AssetManager.preloadImages()` before showing puzzle
2. **Cache Management**: Clear cache between stages to manage memory
3. **WebP Format**: All images from Agent A are WebP for fast loading
4. **Hit Radius**: Use generous hit_radius (40-50px) for mobile touch targets

## Troubleshooting

### AssetLoadException
```
AssetLoadException: Asset not found (asset: assets/...)
```
**Solution:** Ensure assets are added to `pubspec.yaml` and files exist.

### PuzzleDataLoadException
```
PuzzleDataLoadException: Missing required field: puzzle_type
```
**Solution:** Verify JSON matches schema in `development_plan.md`.

### Coordinate Mismatch
```
Touches not registering correctly
```
**Solution:** Ensure `engine.setScale()` is called with correct scale factors. Use `PuzzleCanvas` which handles this automatically.

## Next Steps

- [ ] Implement 6 game screens (title, world map, stage intro, puzzle, result, collection)
- [ ] Add game-specific widgets (stage nodes, sub-stage selector, dialogs)
- [ ] Integrate AdMob (interstitial + rewarded)
- [ ] Implement IAP (ad removal + full unlock)
- [ ] Add audio (BGM + SFX)
- [ ] Implement progress persistence (SharedPreferences)
- [ ] Create JM Travel theme

## Architecture

See `../puzzle_engine/development_plan.md` for complete architecture and interface contracts.

## Support

For issues or questions, see the main project README at `../puzzle_engine/README.md`.
