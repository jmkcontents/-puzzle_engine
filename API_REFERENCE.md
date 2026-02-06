# API Reference

Complete API documentation for the Picture Puzzle Game Engine.

## Table of Contents

- [Agent A: Python Content Pipeline](#agent-a-python-content-pipeline)
- [Agent B: Flutter App](#agent-b-flutter-app)
- [Interface Contract](#interface-contract)

---

## Agent A: Python Content Pipeline

### Processors

#### background_remover.py

**`remove_background(input_path, output_path=None, alpha_matting=False, ...)`**

Remove background from an image using rembg.

**Parameters:**
- `input_path` (str): Path to input image
- `output_path` (str, optional): Path to save output. Auto-generated if None
- `alpha_matting` (bool): Enable alpha matting for better edges. Default: False
- `alpha_matting_foreground_threshold` (int): Foreground threshold 0-255. Default: 240
- `alpha_matting_background_threshold` (int): Background threshold 0-255. Default: 10

**Returns:**
- `str`: Path to output image

**Raises:**
- `FileNotFoundError`: If input file doesn't exist
- `ImportError`: If rembg is not installed

**Example:**
```python
output = remove_background(
    'char.png',
    'char_nobg.png',
    alpha_matting=True
)
```

---

#### image_utils.py

**`optimize_image(input_path, output_path=None, max_size=2048, quality=80, format='WEBP')`**

Optimize image: resize, compress, and convert to WebP.

**Parameters:**
- `input_path` (str): Path to input image
- `output_path` (str, optional): Path to save output
- `max_size` (int): Maximum dimension in pixels. Default: 2048
- `quality` (int): WebP quality 1-100. Default: 80
- `format` (str): Output format ('WEBP', 'PNG', 'JPEG'). Default: 'WEBP'

**Returns:**
- `str`: Path to optimized image

**Example:**
```python
optimized = optimize_image(
    'scene.png',
    'scene.webp',
    max_size=2048,
    quality=80
)
```

**`get_image_dimensions(image_path)`**

Get image width and height.

**Returns:**
- `Tuple[int, int]`: (width, height)

**`create_placeholder_image(width, height, output_path, color=(200,200,200))`**

Create a solid color placeholder image for testing.

---

#### compositor.py

**`composite_character(background_path, character_path, output_path, position=None, scale=1.0, match_brightness=True, match_color=False)`**

Composite character onto background with automatic matching.

**Parameters:**
- `background_path` (str): Path to background image
- `character_path` (str): Path to character image (with transparency)
- `output_path` (str): Path to save composited image
- `position` (Tuple[int, int], optional): (x, y) for placement. Random if None
- `scale` (float): Scale factor for character. Default: 1.0
- `match_brightness` (bool): Adjust character brightness. Default: True
- `match_color` (bool): Adjust color temperature. Default: False (not implemented)

**Returns:**
- `str`: Path to output image

**Example:**
```python
result = composite_character(
    'crowd.png',
    'jm_nobg.png',
    'scene.png',
    position=(500, 300),
    scale=0.4,
    match_brightness=True
)
```

**`calculate_brightness(image)`**

Calculate average brightness of an image (0-255).

**`adjust_brightness(image, target_brightness)`**

Adjust image brightness to match target. Factor clamped 0.5-2.0x.

---

#### spot_diff_generator.py

**`generate_spot_differences(input_path, output_path, num_differences=5, regions=None, diff_types=None, metadata_path=None)`**

Generate spot-the-difference image with multiple differences.

**Parameters:**
- `input_path` (str): Path to original image
- `output_path` (str): Path to save modified image
- `num_differences` (int): Number of differences to create. Default: 5
- `regions` (List[Tuple[int,int,int,int]], optional): List of (x,y,w,h) regions
- `diff_types` (List[str], optional): List of types. Random if None
- `metadata_path` (str, optional): Path to save difference metadata JSON

**Returns:**
- `Tuple[str, List[DifferenceRegion]]`: (output_path, list of difference regions)

**Difference Types:**
- `'color_shift'`: Change object colors
- `'removed'`: Remove objects
- `'mirror'`: Horizontally flip objects
- `'shift'`: Move objects nearby
- `'added'`: Add new objects

**Example:**
```python
output, regions = generate_spot_differences(
    'scene.png',
    'modified.png',
    num_differences=5,
    metadata_path='metadata.json'
)
```

---

#### hidden_object_placer.py

**`place_hidden_objects(background_path, item_paths, item_ids, item_names_ko, item_names_en, output_path, positions=None, scales=None, blend_factor=0.8, metadata_path=None)`**

Place multiple hidden items into a background scene.

**Parameters:**
- `background_path` (str): Path to background image
- `item_paths` (List[str]): List of item image paths
- `item_ids` (List[str]): List of item IDs (e.g., 'passport')
- `item_names_ko` (List[str]): Korean item names
- `item_names_en` (List[str]): English item names
- `output_path` (str): Path to save result
- `positions` (List[Tuple[int,int]], optional): List of (x,y) positions
- `scales` (List[float], optional): Scale factors. Auto 0.3-0.5 if None
- `blend_factor` (float): Blending intensity 0.0-1.0. Default: 0.8
- `metadata_path` (str, optional): Path to save metadata JSON

**Returns:**
- `Tuple[str, List[HiddenItem]]`: (output_path, list of hidden items)

**Example:**
```python
output, items = place_hidden_objects(
    'room.png',
    ['passport.png', 'key.png'],
    ['passport', 'key'],
    ['여권', '열쇠'],
    ['Passport', 'Key'],
    'hidden_scene.png',
    blend_factor=0.8
)
```

---

### Pipeline Orchestrator

#### pipeline.py

**`process` command**

Process a complete puzzle from start to finish.

```bash
python pipeline.py process \
  --game-id jm_travel \
  --stage-id japan \
  --type spot_diff \
  --sub-stage sub1 \
  --scene bg.jpg \
  --output-dir output
```

**Options:**
- `--game-id`: Game identifier. Default: 'jm_travel'
- `--stage-id`: Stage identifier (e.g., 'japan')
- `--type`: Puzzle type ('spot_diff', 'find_char', 'hidden_obj')
- `--sub-stage`: Sub-stage identifier (e.g., 'sub1')
- `--scene`: Background image path
- `--character`: Character image (for find_char)
- `--output-dir`: Output directory. Default: 'output'

**`status` command**

Show pipeline progress for a stage.

```bash
python pipeline.py status --stage-id japan
```

---

## Agent B: Flutter App

### Puzzle Engines

#### PuzzleEngine (Abstract)

Base class for all puzzle engines.

```dart
abstract class PuzzleEngine {
  void initialize(Map<String, dynamic> puzzleData);
  bool handleTouch(double x, double y);
  bool isCompleted();
  double getProgress();
  void dispose();
}
```

**Methods:**
- `initialize(puzzleData)`: Load puzzle from JSON data
- `handleTouch(x, y)`: Handle touch at coordinates. Returns true if hit
- `isCompleted()`: Check if puzzle is finished
- `getProgress()`: Get progress 0.0-1.0
- `dispose()`: Clean up resources

---

#### SpotDifferenceEngine

**Constructor:**
```dart
final engine = SpotDifferenceEngine();
```

**Methods:**

**`void setScale(double scaleX, double scaleY)`**

Set coordinate scale factors for display.

**Example:**
```dart
engine.setScale(
  displayWidth / originalWidth,
  displayHeight / originalHeight
);
```

**`int get foundCount`**

Get number of differences found.

**`int get totalCount`**

Get total number of differences.

**`bool isAnswerFound(int answerId)`**

Check if specific answer was found.

**`List<SpotDifferenceAnswer> getUnfoundAnswers()`**

Get list of unfound answers (for hints).

**`Rect getScaledRegion(Region region)`**

Convert region to display coordinates.

---

#### FindCharacterEngine

**Methods:**

**`void setScale(double scaleX, double scaleY)`**

Set coordinate scale factors.

**`bool get isCharacterFound`**

Check if character has been found.

**`CharacterInfo? get character`**

Get character information.

**`List<DecoyInfo> getDecoys()`**

Get list of decoys.

**`ZoomConfig? get zoomConfig`**

Get zoom configuration.

**`Rect? getCharacterScaledRegion()`**

Get character's region in display coordinates.

---

#### HiddenObjectEngine

**Methods:**

**`void setScale(double scaleX, double scaleY)`**

Set coordinate scale factors.

**`int get foundCount`**

Number of items found.

**`int get totalCount`**

Total number of items.

**`bool isItemFound(String itemId)`**

Check if specific item was found.

**`List<String> get foundItemIds`**

Get list of found item IDs.

**`List<HiddenItemInfo> getUnfoundItems()`**

Get list of unfound items (for hints).

**`HiddenItemInfo? getItem(String itemId)`**

Get item by ID.

**`Rect? getItemScaledRegion(String itemId)`**

Get item's region in display coordinates.

---

### Data Models

#### Region

Pixel-based coordinates with hit detection.

**Constructor:**
```dart
final region = Region(x: 120, y: 50, w: 60, h: 70);
```

**Properties:**
- `int x`: Top-left X coordinate
- `int y`: Top-left Y coordinate
- `int w`: Width in pixels
- `int h`: Height in pixels
- `Offset center`: Center point of region

**Methods:**

**`Rect toRect()`**

Convert to Flutter Rect.

**`Region scale({required double scaleX, required double scaleY})`**

Scale region to display coordinates.

**`Rect toScaledRect({required double scaleX, required double scaleY})`**

Get scaled Rect for display.

**`bool containsPoint(Offset point)`**

Test if point hits region (rectangle test).

**`bool containsPointWithRadius(Offset point, double hitRadius)`**

Test with circular hit radius.

**`bool hits(Offset point, {double hitRadius = 0})`**

Test hit (rectangle OR circle).

---

### Services

#### DataLoader

**`static Future<dynamic> loadPuzzleData(String assetPath)`**

Load puzzle data with automatic type detection.

**Returns:** SpotDifferenceData, FindCharacterData, or HiddenObjectData

**Throws:** PuzzleDataLoadException

**Example:**
```dart
final data = await DataLoader.loadPuzzleData(
  'assets/jm_travel/data/japan/sub1.json'
);
```

**`static Future<SpotDifferenceData> loadSpotDifferenceData(String assetPath)`**

Type-safe loading of spot difference puzzle.

**`static String getPuzzleDataPath({required String gameId, required String stageId, required String subStageId})`**

Build asset path for puzzle data.

**Returns:** `'assets/{gameId}/data/{stageId}/{subStageId}.json'`

---

#### AssetManager

**`static Future<ui.Image> loadImage(String assetPath)`**

Load image with automatic caching.

**`static Future<void> preloadImage(String assetPath)`**

Preload image without returning it.

**`static Future<void> preloadImages(List<String> assetPaths)`**

Preload multiple images concurrently.

**`static ImageProvider getImageProvider(String assetPath)`**

Get ImageProvider for Image widget.

**`static bool isCached(String assetPath)`**

Check if image is cached.

**`static void clearImage(String assetPath)`**

Clear specific image from cache.

**`static void clearAll()`**

Clear all cached images.

**`static int get cacheSize`**

Get number of cached images.

---

### Widgets

#### PuzzleCanvas

**Constructor:**
```dart
PuzzleCanvas({
  required Widget child,
  double minScale = 1.0,
  double maxScale = 4.0,
  double initialScale = 1.0,
  void Function(Offset localPosition)? onTap,
  Color backgroundColor = Colors.black,
  bool clipBehavior = true,
})
```

**Properties:**
- `child`: Image widget to display
- `minScale`: Minimum zoom scale
- `maxScale`: Maximum zoom scale
- `initialScale`: Initial zoom scale
- `onTap`: Callback with tap position (in image coordinates)
- `backgroundColor`: Background color
- `clipBehavior`: Whether to clip to bounds

---

#### PuzzleCanvasBuilder

**Constructor:**
```dart
PuzzleCanvasBuilder({
  required String imagePath,
  double minScale = 1.0,
  double maxScale = 4.0,
  double initialScale = 1.0,
  void Function(Offset imagePosition)? onTap,
  Widget? loadingWidget,
  Widget Function(Object error)? errorBuilder,
})
```

**Properties:**
- `imagePath`: Asset path to image
- `onTap`: Callback with transformed image position
- `loadingWidget`: Widget to show while loading
- `errorBuilder`: Error widget builder

**Example:**
```dart
PuzzleCanvasBuilder(
  imagePath: 'assets/jm_travel/images/japan/sub1.webp',
  maxScale: 4.0,
  onTap: (imagePos) {
    final hit = engine.handleTouch(imagePos.dx, imagePos.dy);
  },
)
```

---

## Interface Contract

### Coordinate System

**All coordinates use pixel values from original image dimensions.**

```json
{
  "region": {"x": 120, "y": 50, "w": 60, "h": 70},
  "image_dimensions": {"width": 1024, "height": 1366}
}
```

**Conversion to display coordinates:**
```dart
final scaleX = displayWidth / originalWidth;
final scaleY = displayHeight / originalHeight;

// Touch position in original coordinates
final originalX = displayX / scaleX;
final originalY = displayY / scaleY;
```

**PuzzleCanvas handles this automatically!**

### JSON Schemas

See `development_plan.md` sections 3.1-3.5 for complete schemas:
- game.json
- Spot Difference (sub2.json)
- Find Character (sub1.json)
- Hidden Object (sub3.json)
- Boss Stage Combo (sub5.json)

### File Naming Conventions

**Images:**
```
{sub_stage_id}_{puzzle_type}[_variant].webp
```

Examples:
- `sub1_findchar.webp`
- `sub2_spotdiff_original.webp`
- `sub2_spotdiff_modified.webp`
- `sub3_hidden.webp`

**Data:**
```
{sub_stage_id}.json
```

Example: `sub1.json`, `sub2.json`

### Asset Directory Structure

```
assets/{game_id}/
├── game.json
├── images/{stage_id}/
│   ├── sub1_findchar.webp
│   ├── sub2_spotdiff_original.webp
│   └── sub2_spotdiff_modified.webp
└── data/{stage_id}/
    ├── sub1.json
    └── sub2.json
```

---

## Error Handling

### Python

All processors use click.Abort() on error:
```python
try:
    result = process_puzzle(...)
except Exception as e:
    print(f"✗ Error: {e}")
    raise click.Abort()
```

### Flutter

Custom exceptions with detailed messages:
```dart
try {
  final data = await DataLoader.loadPuzzleData(path);
} on PuzzleDataLoadException catch (e) {
  print('Failed: ${e.message}');
  print('File: ${e.filePath}');
  print('Cause: ${e.originalError}');
}

try {
  final image = await AssetManager.loadImage(path);
} on AssetLoadException catch (e) {
  print('Failed: ${e.message}');
  print('Asset: ${e.assetPath}');
}
```

---

## Version History

**v0.1.0** (2026-02-06)
- Initial release
- Agent A: 5 processors + pipeline orchestrator
- Agent B: 3 engines + models + services + widgets
- Interface contract: 100% implemented
- Tests: All passing

---

## Support

For questions or issues, see:
- Main README: `puzzle_engine/README.md`
- Python Pipeline: `puzzle-content-pipeline/README.md`
- Flutter App: `flutter-app/README.md`
