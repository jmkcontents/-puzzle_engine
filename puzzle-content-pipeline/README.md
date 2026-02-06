# Picture Puzzle Game Engine - Content Pipeline

Agent A: Python Content Pipeline for automated puzzle asset generation.

## Overview

This pipeline automates the creation of puzzle game assets:
- **Background Removal**: Extract characters/items with transparent backgrounds (rembg)
- **Image Optimization**: WebP conversion, resizing, compression
- **Character Compositing**: Place characters in crowd scenes with brightness matching
- **Spot Difference Generation**: Create modified images with 5 types of differences
- **Hidden Object Placement**: Hide items in cluttered scenes with natural blending

## Quick Start

### Installation

```bash
# Install dependencies
pip install -r requirements.txt

# Optional: Install rembg for background removal (requires ~1GB download)
pip install rembg
```

### Basic Usage

```bash
# Process a complete spot-the-difference puzzle
python pipeline.py process \
  --stage-id japan \
  --type spot_diff \
  --sub-stage sub1 \
  --scene raw_assets/backgrounds/tokyo_street.jpg

# Process a find-the-character puzzle
python pipeline.py process \
  --stage-id japan \
  --type find_char \
  --sub-stage sub2 \
  --scene raw_assets/backgrounds/shibuya_crossing.jpg \
  --character raw_assets/characters/jm.png

# Check pipeline status
python pipeline.py status --stage-id japan
```

## Processors

### 1. Background Remover

Remove backgrounds from character/item images automatically.

```bash
# Single image
python processors/background_remover.py \
  --input raw_assets/characters/jm.png \
  --output raw_assets/characters/jm_nobg.png

# Batch processing
python processors/background_remover.py \
  --input raw_assets/characters \
  --output raw_assets/characters_nobg \
  --batch \
  --alpha-matting  # Better edge quality
```

**Features:**
- rembg-based automatic background removal
- Alpha matting for smooth edges
- Batch processing support
- PNG output with transparency

### 2. Image Utils

Optimize images for game assets (WebP, resizing, compression).

```bash
# Single image
python processors/image_utils.py \
  --input scene.png \
  --output scene.webp \
  --max-size 2048 \
  --quality 80

# Batch processing
python processors/image_utils.py \
  --input raw_assets/backgrounds \
  --output output/optimized \
  --batch \
  --quality 80
```

**Features:**
- WebP conversion (80% quality default)
- Automatic resizing (max 2048px)
- Batch processing with size reduction stats
- Placeholder image generator for testing

**Optimization Results:**
- Typical reduction: 60-80% file size
- Maintains visual quality
- Fast loading on mobile devices

### 3. Character Compositor

Composite characters onto background scenes with automatic matching.

```bash
# Single character
python processors/compositor.py \
  --background raw_assets/backgrounds/crowd.png \
  --character raw_assets/characters/jm_nobg.png \
  --output output/scene.png \
  --scale 0.4 \
  --position 500 300

# Multiple characters (crowd scene)
python processors/compositor.py \
  --background crowd_bg.png \
  --character char1.png \
  --character char2.png \
  --character char3.png \
  --output crowd_scene.png \
  --no-brightness  # Disable auto-brightness matching
```

**Features:**
- Automatic brightness matching to background
- Random or specified positioning
- Character scaling (0.1 - 2.0x)
- Multi-character support
- Smart color adjustment (clamped 0.5-2.0x)

### 4. Spot Difference Generator

Generate modified images with automated differences.

```bash
# Auto-generate 5 random differences
python processors/spot_diff_generator.py \
  --input scene.png \
  --output scene_modified.png \
  --num 5 \
  --metadata metadata.json \
  --seed 42  # Reproducible results

# Generate specific types
# (Requires code modification to specify types)
```

**Difference Types:**
1. **color_shift**: Hue/saturation changes (0.5x factor)
2. **removed**: Remove objects with smart background filling
3. **mirror**: Horizontal flip of objects
4. **shift**: Move objects 10-30px
5. **added**: Add new colored rectangles

**Output:**
- Modified image (PNG)
- Metadata JSON with regions and types
- Auto-calculated hit radii

### 5. Hidden Object Placer

Place hidden items into cluttered scenes with natural blending.

```bash
python processors/hidden_object_placer.py \
  --background cluttered_room.png \
  --item passport.png \
  --item sunglasses.png \
  --item key.png \
  --id passport --id sunglasses --id key \
  --name-ko 여권 --name-ko 선글라스 --name-ko 열쇠 \
  --name-en Passport --name-en Sunglasses --name-en Key \
  --output hidden_scene.png \
  --metadata metadata.json \
  --blend 0.8
```

**Features:**
- Natural blending:
  - Brightness matching to background
  - Opacity adjustment (0.8 default)
  - Gaussian blur for soft edges
- Auto-scaling (0.3-0.5x for hiding)
- Bilingual item names (Korean/English)
- Auto-calculated hit radii (1.2x item size)
- Random or specified positioning

## Pipeline Orchestrator

The `pipeline.py` orchestrator ties everything together.

### Commands

#### process

Process a complete puzzle (background → compositing → generation → JSON).

```bash
python pipeline.py process \
  --game-id jm_travel \
  --stage-id japan \
  --type spot_diff \
  --sub-stage sub1 \
  --scene raw_assets/backgrounds/tokyo.jpg \
  --output-dir output
```

**Options:**
- `--game-id`: Game identifier (default: jm_travel)
- `--stage-id`: Stage identifier (e.g., japan, thailand)
- `--type`: Puzzle type (spot_diff, find_char, hidden_obj)
- `--sub-stage`: Sub-stage identifier (e.g., sub1, sub2)
- `--scene`: Background image path
- `--character`: Character image (for find_char type)
- `--output-dir`: Output directory (default: output)

**Output Structure:**
```
output/jm_travel/
├── images/japan/
│   ├── sub1_spotdiff_original.webp
│   ├── sub1_spotdiff_modified.webp
│   └── sub2_findchar.webp
└── data/japan/
    ├── sub1.json  # Interface contract compliant
    └── sub2.json
```

#### status

Show pipeline progress for a stage.

```bash
python pipeline.py status --stage-id japan
```

**Output:**
```
jm_travel/japan - 5 puzzles
────────────────────────────────────────────────────────────
🔍 sub1     spot_difference      sub1.json
👤 sub2     find_character       sub2.json
🎯 sub3     hidden_object        sub3.json
🔍 sub4     spot_difference      sub4.json
👤 sub5     find_character_combo sub5.json
```

## JSON Output Format

All generated JSON files match the **Interface Contract** from `development_plan.md`.

### Spot Difference Example

```json
{
  "sub_stage_id": "sub2",
  "stage_id": "japan",
  "game_id": "jm_travel",
  "puzzle_type": "spot_difference",
  "difficulty": "normal",
  "time_limit_seconds": 120,
  "images": {
    "original": "images/japan/sub2_spotdiff_original.webp",
    "modified": "images/japan/sub2_spotdiff_modified.webp"
  },
  "image_dimensions": {
    "width": 1024,
    "height": 1366
  },
  "answers": [
    {
      "id": 1,
      "region": {"x": 120, "y": 50, "w": 60, "h": 70},
      "hit_radius": 40,
      "type": "color_shift",
      "description_ko": "차이점 1",
      "description_en": "Difference 1"
    }
  ],
  "hints": []
}
```

## Development Workflow

### For New Stages

1. **Prepare Raw Assets**
   ```
   raw_assets/jm_travel/
   ├── backgrounds/
   │   ├── tokyo_street.jpg
   │   ├── shibuya_crossing.jpg
   │   └── temple.jpg
   ├── characters/
   │   └── jm.png
   └── items/
       ├── passport.png
       ├── sunglasses.png
       └── camera.png
   ```

2. **Remove Backgrounds** (if needed)
   ```bash
   python processors/background_remover.py \
     --input raw_assets/jm_travel/characters \
     --output raw_assets/jm_travel/characters_nobg \
     --batch --alpha-matting
   ```

3. **Process Puzzles**
   ```bash
   # Sub-stage 1: Find character
   python pipeline.py process --stage-id japan --type find_char \
     --sub-stage sub1 --scene raw_assets/backgrounds/crowd.jpg \
     --character raw_assets/characters/jm_nobg.png

   # Sub-stage 2: Spot difference
   python pipeline.py process --stage-id japan --type spot_diff \
     --sub-stage sub2 --scene raw_assets/backgrounds/room.jpg
   ```

4. **Verify Output**
   ```bash
   python pipeline.py status --stage-id japan
   ```

5. **Test in Flutter App**
   - Copy `output/jm_travel/` to `flutter-app/assets/jm_travel/`
   - Run Flutter app to test puzzles

## Troubleshooting

### rembg Not Installed
```
Warning: rembg not installed. Install with: pip install rembg
```
**Solution:** Background removal is optional. If you don't need it, ignore this warning. To install: `pip install rembg` (requires ~1GB download for AI model).

### Image Too Large
```
Error: Character is larger than background
```
**Solution:** Use `--scale` option with compositor to resize character (e.g., `--scale 0.3`).

### JSON Validation Errors
**Solution:** Ensure all required fields are present. Check `development_plan.md` for JSON schemas.

## Performance Tips

1. **Batch Processing**: Use `--batch` flag for multiple images
2. **WebP Quality**: Adjust `--quality` (60-90) based on needs
   - 60: Smaller files, slight quality loss
   - 80: Recommended balance
   - 90: Near-original quality, larger files
3. **Max Size**: Keep images at 2048px max for mobile performance
4. **Caching**: Processed images are not cached; re-running recreates files

## Architecture

See `../puzzle_engine/development_plan.md` for complete architecture documentation and interface contracts.

## Support

For issues or questions, see the main project README at `../puzzle_engine/README.md`.
