# Picture Puzzle Game Engine — Development Plan

## Project Overview

| Item | Detail |
|------|--------|
| **Phase 1 Product** | "Find JM!" — A travel YouTuber-themed picture puzzle game |
| **Long-term Goal** | Reusable picture puzzle game production engine |
| **Puzzle Types** | Spot the Difference, Hidden Object, Find the Character (Where's Waldo style) |
| **Tech Stack** | Flutter (app) / Python (content pipeline) / React (admin tool) |
| **Image Generation** | Super Grok (manual) → Code processing (automated) |
| **Monetization** | AdMob (interstitial + rewarded) + IAP |

### Game Concept

A travel YouTuber named **JM** travels to different countries. Each country is a stage with 5 sub-stages of different puzzle types. Players find JM in crowded scenes, spot differences in detailed illustrations, and locate hidden travel items.

---

## System Architecture

```
┌─────────────┐     ┌──────────────────┐     ┌─────────────┐     ┌──────────────┐
│  Super Grok  │────▶│  Content          │────▶│  Admin       │────▶│  Flutter      │
│  (manual)    │     │  Pipeline         │     │  Tool        │     │  App          │
│              │     │  (Python)         │     │  (React)     │     │              │
│ - backgrounds│     │ - bg removal      │     │ - coordinate │     │ - gameplay   │
│ - characters │     │ - compositing     │     │   marking    │     │ - ads/IAP    │
│ - items      │     │ - spot diff gen   │     │ - QA/preview │     │ - progress   │
└─────────────┘     └──────────────────┘     └─────────────┘     └──────────────┘
                    ╰─────── Agent A ────────────────────╯     ╰── Agent B ──╯
```

---

## Parallel Development Strategy

### Agent A: Content Pipeline + Admin Tool

**Scope:** Everything that produces game assets and puzzle data.

- Python content pipeline (background removal, compositing, spot-diff generation)
- React admin tool (coordinate marking, preview, JSON export)
- Asset production for all stages

**Output:** Final puzzle images + puzzle data JSON files conforming to the interface contract.

### Agent B: Flutter App

**Scope:** Everything the player sees and interacts with.

- Puzzle engines (touch detection, zoom/pan, state management)
- Game UI (world map, puzzle screen, results, collection)
- Monetization (AdMob, IAP)
- Asset loading and caching

**Input:** Puzzle images + puzzle data JSON files conforming to the interface contract.

### Parallel Execution Flow

```
Week 1-2          Week 2-3          Week 3-5          Week 5-6
─────────────────────────────────────────────────────────────────
                                                        
Agent A:  Pipeline ────▶ Admin Tool ────▶ Asset Production ──┐
                                                             │ Integration
Agent B:  Engine + UI (with dummy data) ─────────────────────┘ & QA
                                                             │
                                                          Launch
```

**Critical Path:** The interface contract below must be agreed upon BEFORE either agent begins work. Agent B develops with dummy JSON + placeholder images, then swaps in real assets from Agent A.

---

## Interface Contract

This is the binding agreement between Agent A and Agent B. All data exchange happens through JSON files and image assets following these exact specifications.

### 1. Coordinate System

**All coordinates use pixel values based on the ORIGINAL image dimensions.**

```
Origin (0,0) ─────────────────▶ X (width)
│
│   Region Definition:
│   {
│     "x": 120,      ← left edge (pixels from left)
│     "y": 50,       ← top edge (pixels from top)
│     "w": 60,       ← width in pixels
│     "h": 70        ← height in pixels
│   }
│
▼ Y (height)
```

**Why pixels, not ratios:** Pixel coordinates are deterministic from the pipeline output. The Flutter app converts to display coordinates at runtime based on the rendered image size.

```dart
// Flutter conversion example
double scaleX = displayWidth / originalImageWidth;
double scaleY = displayHeight / originalImageHeight;
Rect hitBox = Rect.fromLTWH(
  answer.x * scaleX, answer.y * scaleY,
  answer.w * scaleX, answer.h * scaleY,
);
```

### 2. Asset Directory Structure

```
assets/
└── {game_id}/                          # e.g., "jm_travel"
    ├── game.json                       # Game metadata
    ├── images/
    │   └── {stage_id}/                 # e.g., "japan"
    │       ├── sub1_findchar.webp
    │       ├── sub2_spotdiff_original.webp
    │       ├── sub2_spotdiff_modified.webp
    │       ├── sub3_hidden.webp
    │       ├── sub4_spotdiff_original.webp
    │       ├── sub4_spotdiff_modified.webp
    │       └── sub5_findchar.webp
    ├── data/
    │   └── {stage_id}/
    │       ├── sub1.json
    │       ├── sub2.json
    │       ├── sub3.json
    │       ├── sub4.json
    │       └── sub5.json
    ├── ui/
    │   ├── world_map.webp
    │   ├── stage_thumbnails/
    │   │   ├── japan.webp
    │   │   ├── thailand.webp
    │   │   └── france.webp
    │   └── jm_intros/                  # YouTube thumbnail style intros
    │       ├── japan.webp
    │       └── thailand.webp
    └── audio/
        ├── bgm_main.mp3
        ├── sfx_found.mp3
        ├── sfx_wrong.mp3
        ├── sfx_complete.mp3
        └── sfx_hint.mp3
```

**File naming conventions:**
- Images: `{sub_stage_short}_{puzzle_type}[_variant].webp`
- Data: `{sub_stage_short}.json` (matches image naming)
- All images: WebP format, max 2048px on longest edge
- Thumbnails/UI: WebP, max 512px

### 3. JSON Schemas

#### 3.1 Game Metadata (`game.json`)

```json
{
  "game_id": "jm_travel",
  "game_name": "Find JM!",
  "version": "1.0.0",
  "character": {
    "name": "JM",
    "description": "Travel YouTuber"
  },
  "stages": [
    {
      "stage_id": "japan",
      "stage_name": "Japan — Tokyo",
      "order": 1,
      "unlock_type": "free",
      "thumbnail": "ui/stage_thumbnails/japan.webp",
      "intro_image": "ui/jm_intros/japan.webp",
      "intro_text": "Today we're in Tokyo! Can you find me in the crowd?",
      "sub_stages": ["sub1", "sub2", "sub3", "sub4", "sub5"]
    },
    {
      "stage_id": "thailand",
      "stage_name": "Thailand — Bangkok",
      "order": 2,
      "unlock_type": "ad_reward",
      "thumbnail": "ui/stage_thumbnails/thailand.webp",
      "intro_image": "ui/jm_intros/thailand.webp",
      "intro_text": "Sawasdee! Bangkok is amazing! Try to spot me!",
      "sub_stages": ["sub1", "sub2", "sub3", "sub4", "sub5"]
    }
  ]
}
```

**`unlock_type` values:**
- `"free"` — available immediately
- `"ad_reward"` — watch rewarded ad to unlock
- `"iap"` — requires in-app purchase (full unlock pack)
- `"prev_clear"` — unlocked after clearing previous stage

#### 3.2 Spot the Difference (`sub2.json` example)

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
      "region": { "x": 120, "y": 50, "w": 60, "h": 70 },
      "hit_radius": 40,
      "type": "color_shift",
      "description_ko": "등불 색상 변경",
      "description_en": "Lantern color changed"
    },
    {
      "id": 2,
      "region": { "x": 300, "y": 200, "w": 60, "h": 80 },
      "hit_radius": 45,
      "type": "removed",
      "description_ko": "마네키네코 제거",
      "description_en": "Lucky cat removed"
    },
    {
      "id": 3,
      "region": { "x": 500, "y": 30, "w": 60, "h": 50 },
      "hit_radius": 35,
      "type": "mirror",
      "description_ko": "시계 좌우반전",
      "description_en": "Clock mirrored"
    },
    {
      "id": 4,
      "region": { "x": 50, "y": 300, "w": 100, "h": 100 },
      "hit_radius": 50,
      "type": "removed",
      "description_ko": "분재 제거",
      "description_en": "Bonsai removed"
    },
    {
      "id": 5,
      "region": { "x": 250, "y": 350, "w": 40, "h": 20 },
      "hit_radius": 30,
      "type": "shift",
      "description_ko": "젓가락 위치 이동",
      "description_en": "Chopsticks moved"
    }
  ],
  "hints": [
    { "answer_id": 1, "text_ko": "천장을 잘 살펴보세요", "text_en": "Look at the ceiling" },
    { "answer_id": 2, "text_ko": "카운터 위에 뭔가 없어졌어요", "text_en": "Something is missing from the counter" },
    { "answer_id": 3, "text_ko": "시간을 확인해보세요", "text_en": "Check the time" },
    { "answer_id": 4, "text_ko": "창가를 살펴보세요", "text_en": "Look near the window" },
    { "answer_id": 5, "text_ko": "테이블 위를 자세히 보세요", "text_en": "Look carefully at the table" }
  ]
}
```

**`type` enum values for spot_difference:**
- `"color_shift"` — color of object changed
- `"removed"` — object deleted
- `"added"` — new object inserted
- `"mirror"` — object horizontally flipped
- `"shift"` — object moved slightly

#### 3.3 Find the Character (`sub1.json` example)

```json
{
  "sub_stage_id": "sub1",
  "stage_id": "japan",
  "game_id": "jm_travel",
  "puzzle_type": "find_character",
  "difficulty": "easy",
  "time_limit_seconds": null,
  "images": {
    "scene": "images/japan/sub1_findchar.webp"
  },
  "image_dimensions": {
    "width": 1536,
    "height": 2048
  },
  "character": {
    "name": "JM",
    "region": { "x": 680, "y": 920, "w": 55, "h": 80 },
    "hit_radius": 50
  },
  "decoys": [
    {
      "id": 1,
      "description": "Red jacket tourist",
      "region": { "x": 200, "y": 600, "w": 50, "h": 75 }
    }
  ],
  "zoom": {
    "min_scale": 1.0,
    "max_scale": 4.0,
    "initial_scale": 1.0
  },
  "hints": [
    { "text_ko": "시부야 교차로의 가운데쯤을 봐보세요", "text_en": "Look around the middle of the crossing" },
    { "text_ko": "카메라를 들고 있는 사람을 찾아보세요", "text_en": "Look for someone holding a camera" }
  ]
}
```

#### 3.4 Hidden Object (`sub3.json` example)

```json
{
  "sub_stage_id": "sub3",
  "stage_id": "japan",
  "game_id": "jm_travel",
  "puzzle_type": "hidden_object",
  "difficulty": "normal",
  "time_limit_seconds": 90,
  "images": {
    "scene": "images/japan/sub3_hidden.webp"
  },
  "image_dimensions": {
    "width": 1024,
    "height": 1366
  },
  "items": [
    {
      "id": "passport",
      "name_ko": "여권",
      "name_en": "Passport",
      "icon": "images/japan/items/passport_icon.webp",
      "region": { "x": 450, "y": 800, "w": 35, "h": 45 },
      "hit_radius": 35
    },
    {
      "id": "sunglasses",
      "name_ko": "선글라스",
      "name_en": "Sunglasses",
      "icon": "images/japan/items/sunglasses_icon.webp",
      "region": { "x": 120, "y": 350, "w": 40, "h": 20 },
      "hit_radius": 30
    },
    {
      "id": "compass",
      "name_ko": "나침반",
      "name_en": "Compass",
      "icon": "images/japan/items/compass_icon.webp",
      "region": { "x": 780, "y": 1100, "w": 30, "h": 30 },
      "hit_radius": 30
    },
    {
      "id": "postcard",
      "name_ko": "엽서",
      "name_en": "Postcard",
      "icon": "images/japan/items/postcard_icon.webp",
      "region": { "x": 600, "y": 200, "w": 50, "h": 35 },
      "hit_radius": 35
    },
    {
      "id": "key",
      "name_ko": "열쇠",
      "name_en": "Key",
      "icon": "images/japan/items/key_icon.webp",
      "region": { "x": 300, "y": 950, "w": 25, "h": 40 },
      "hit_radius": 30
    }
  ],
  "hints": [
    { "item_id": "passport", "text_ko": "파란색 표지를 찾아보세요", "text_en": "Look for a blue cover" },
    { "item_id": "sunglasses", "text_ko": "반짝이는 걸 찾아보세요", "text_en": "Look for something shiny" },
    { "item_id": "compass", "text_ko": "둥근 금속 물체를 찾아보세요", "text_en": "Look for a round metallic object" },
    { "item_id": "postcard", "text_ko": "우표가 붙은 걸 찾아보세요", "text_en": "Look for something with a stamp" },
    { "item_id": "key", "text_ko": "금빛 나는 걸 찾아보세요", "text_en": "Look for something golden" }
  ]
}
```

#### 3.5 Boss Stage — Combined Find Character + Hidden Object (`sub5.json`)

```json
{
  "sub_stage_id": "sub5",
  "stage_id": "japan",
  "game_id": "jm_travel",
  "puzzle_type": "find_character_combo",
  "difficulty": "hard",
  "time_limit_seconds": 60,
  "images": {
    "scene": "images/japan/sub5_findchar.webp"
  },
  "image_dimensions": {
    "width": 1536,
    "height": 2048
  },
  "character": {
    "name": "JM",
    "variant": "disguised_japan",
    "region": { "x": 1200, "y": 1600, "w": 45, "h": 65 },
    "hit_radius": 45
  },
  "decoys": [
    { "id": 1, "description": "Red beanie person", "region": { "x": 400, "y": 500, "w": 50, "h": 75 } },
    { "id": 2, "description": "Red jacket person", "region": { "x": 700, "y": 300, "w": 50, "h": 75 } },
    { "id": 3, "description": "Camera tourist", "region": { "x": 100, "y": 800, "w": 50, "h": 75 } },
    { "id": 4, "description": "Backpacker", "region": { "x": 900, "y": 1200, "w": 50, "h": 75 } },
    { "id": 5, "description": "Red cap person", "region": { "x": 1300, "y": 700, "w": 50, "h": 75 } }
  ],
  "bonus_items": [
    {
      "id": "camera_cap",
      "name_ko": "렌즈캡",
      "name_en": "Lens Cap",
      "icon": "images/japan/items/camera_cap_icon.webp",
      "region": { "x": 550, "y": 1400, "w": 25, "h": 25 },
      "hit_radius": 25
    }
  ],
  "zoom": {
    "min_scale": 1.0,
    "max_scale": 5.0,
    "initial_scale": 1.0
  },
  "objectives": [
    { "type": "find_character", "required": true },
    { "type": "find_bonus_items", "required": false }
  ],
  "hints": [
    { "text_ko": "JM이 변장했어요! 흰 스니커즈를 찾아보세요", "text_en": "JM is disguised! Look for white sneakers" },
    { "text_ko": "화면 구석을 잘 살펴보세요", "text_en": "Check the corners carefully" }
  ]
}
```

### 4. Common Data Types Reference

```
puzzle_type enum:
  "spot_difference"         — Two images, find differences
  "find_character"          — Single image, find JM
  "hidden_object"           — Single image, find hidden items
  "find_character_combo"    — Find JM + bonus hidden items (boss stage)

difficulty enum:
  "easy"
  "normal"
  "hard"

unlock_type enum:
  "free"
  "ad_reward"
  "iap"
  "prev_clear"

Region object:
  { "x": int, "y": int, "w": int, "h": int }
  All values in pixels, relative to original image dimensions.

hit_radius: int
  Touch detection radius in pixels (from region center).
  Compensates for finger size. Typically 30-50px.

time_limit_seconds: int | null
  null means no time limit.
```

### 5. Dummy Data for Agent B

Agent B should create dummy JSON files following the schemas above with placeholder values. Use solid-color rectangle images (e.g., 1024x1366 gray PNG) as placeholder images during development.

**Minimum dummy data set:**
- `game.json` with 1 stage (japan), 5 sub-stages
- 5 sub-stage JSON files with sample coordinates
- Placeholder images at correct dimensions

This allows Agent B to fully develop and test all game mechanics before real assets are ready.

---

## Agent A: Detailed Task Plan

### A-1. Python Content Pipeline

#### Directory Structure

```
puzzle-content-pipeline/
├── config/
│   ├── games/
│   │   └── jm_travel/
│   │       ├── game.yaml
│   │       ├── characters/
│   │       │   └── jm.yaml
│   │       └── stages/
│   │           ├── japan.yaml
│   │           ├── thailand.yaml
│   │           └── france.yaml
│   └── puzzle_types/
│       ├── spot_difference.yaml
│       ├── hidden_object.yaml
│       └── find_character.yaml
│
├── raw_assets/
│   └── jm_travel/
│       ├── backgrounds/
│       ├── characters/
│       └── items/
│
├── processors/
│   ├── __init__.py
│   ├── background_remover.py
│   ├── compositor.py
│   ├── spot_diff_generator.py
│   ├── hidden_object_placer.py
│   └── image_utils.py
│
├── pipeline.py
├── requirements.txt
└── output/
```

#### Tasks

| # | Task | Description | Output |
|---|------|-------------|--------|
| A1-1 | Project setup | Python project, requirements, directory structure | Project skeleton |
| A1-2 | Background remover | rembg-based background removal for characters/items | `background_remover.py` |
| A1-3 | Character compositor | Composite JM onto crowd scenes with size/color matching | `compositor.py` |
| A1-4 | Spot diff generator | Generate modified images with 5 types of differences | `spot_diff_generator.py` |
| A1-5 | Hidden object placer | Place items into cluttered backgrounds with blending | `hidden_object_placer.py` |
| A1-6 | Pipeline CLI | CLI tool to process entire stages | `pipeline.py` |
| A1-7 | Image optimization | WebP conversion, size limits, quality optimization | `image_utils.py` |

#### Key Dependencies

```
# requirements.txt
Pillow>=10.0
rembg>=2.0
numpy
pyyaml
click               # CLI framework
```

### A-2. Admin Tool (React Web)

#### Tasks

| # | Task | Description | Output |
|---|------|-------------|--------|
| A2-1 | Project setup | React + Canvas API project | Project skeleton |
| A2-2 | Image canvas | Zoomable/pannable image viewer | Canvas component |
| A2-3 | Bounding box editor | Click+drag to define regions on image | Region editor |
| A2-4 | Spot diff mode | Mark object regions, select diff types, preview | Spot diff editor |
| A2-5 | Find char mode | Place character sprite, resize, preview | Character placer |
| A2-6 | Hidden object mode | Place items, adjust blending, preview | Item placer |
| A2-7 | JSON export | Export puzzle data matching interface contract | JSON exporter |
| A2-8 | QA play mode | Simple click-to-test puzzle playability | QA tester |

### A-3. Asset Production

| # | Task | Description |
|---|------|-------------|
| A3-1 | Japan stage | Generate all 5 sub-stage assets for Japan |
| A3-2 | Thailand stage | Generate all 5 sub-stage assets for Thailand |
| A3-3 | France stage | Generate all 5 sub-stage assets for France |
| A3-4 | UI assets | World map, thumbnails, JM intro images |
| A3-5 | Audio assets | BGM + SFX sourcing/creation |
| A3-6 | Final QA | Play through all 15 puzzles in admin tool |

---

## Agent B: Detailed Task Plan

### B-1. Flutter Project Structure

```
lib/
├── core/                               # Reusable puzzle engine
│   ├── engine/
│   │   ├── puzzle_engine.dart              # Abstract base class
│   │   ├── spot_difference_engine.dart     # Spot diff logic
│   │   ├── hidden_object_engine.dart       # Hidden object logic
│   │   └── find_character_engine.dart      # Find char logic (incl. combo)
│   ├── models/
│   │   ├── game_config.dart                # Parses game.json
│   │   ├── stage_model.dart                # Stage data model
│   │   ├── sub_stage_model.dart            # Sub-stage data model
│   │   ├── puzzle_data.dart                # Union type for all puzzle data
│   │   ├── region.dart                     # Region + hit detection
│   │   └── player_progress.dart            # Progress tracking model
│   ├── services/
│   │   ├── asset_manager.dart              # Image loading + caching
│   │   ├── data_loader.dart                # JSON parsing + validation
│   │   ├── progress_service.dart           # SharedPreferences persistence
│   │   ├── hint_service.dart               # Hint logic + ad integration
│   │   ├── audio_service.dart              # SFX + BGM
│   │   └── timer_service.dart              # Countdown timer
│   └── widgets/
│       ├── puzzle_canvas.dart              # InteractiveViewer wrapper
│       ├── touch_detector.dart             # Hit testing overlay
│       ├── found_effect.dart               # Discovery animation
│       ├── hint_highlight.dart             # Hint circle/glow effect
│       ├── timer_bar.dart                  # Timer display
│       ├── item_checklist.dart             # Hidden object item list
│       └── dual_image_viewer.dart          # Side-by-side for spot diff
│
├── games/
│   └── jm_travel/                      # JM Travel specific
│       ├── jm_app.dart                     # Game entry point
│       ├── screens/
│       │   ├── splash_screen.dart
│       │   ├── title_screen.dart
│       │   ├── world_map_screen.dart       # Stage selection
│       │   ├── stage_intro_screen.dart     # JM YouTube thumbnail intro
│       │   ├── puzzle_screen.dart          # Puzzle play (connects to engine)
│       │   ├── result_screen.dart          # Clear results + stars
│       │   └── collection_screen.dart      # JM vlog collection
│       ├── widgets/
│       │   ├── stage_node.dart             # World map stage button
│       │   ├── sub_stage_selector.dart     # Sub-stage list
│       │   └── jm_dialog.dart              # JM character speech bubble
│       └── theme/
│           └── jm_theme.dart               # Colors, fonts, decorations
│
├── monetization/
│   ├── ad_manager.dart                     # AdMob wrapper
│   ├── iap_manager.dart                    # In-app purchase
│   └── reward_manager.dart                 # Rewarded ad logic
│
└── main.dart
```

### B-2. Tasks

| # | Task | Description | Output |
|---|------|-------------|--------|
| B1-1 | Project setup | Flutter project, dependencies, folder structure | Project skeleton |
| B1-2 | Data models | All models matching JSON schemas + JSON parsing | `models/` |
| B1-3 | Dummy data | Placeholder JSON + images for development | `assets/` |
| B1-4 | Asset manager | Load images from local bundle (Phase 1) | `asset_manager.dart` |
| B1-5 | Data loader | Parse JSON, validate, create typed puzzle objects | `data_loader.dart` |
| B2-1 | Puzzle canvas | InteractiveViewer with zoom/pan + coordinate mapping | `puzzle_canvas.dart` |
| B2-2 | Touch detector | Hit testing against regions with hit_radius | `touch_detector.dart` |
| B2-3 | Spot diff engine | Two-image comparison, found state, completion | `spot_difference_engine.dart` |
| B2-4 | Find char engine | Single image zoom/pan, character detection | `find_character_engine.dart` |
| B2-5 | Hidden object engine | Item checklist, multi-target detection | `hidden_object_engine.dart` |
| B2-6 | Found effect | Sparkle/circle animation on discovery | `found_effect.dart` |
| B2-7 | Hint system | Highlight region, rewarded ad trigger | `hint_service.dart` |
| B2-8 | Timer | Countdown with visual bar | `timer_service.dart` + `timer_bar.dart` |
| B3-1 | Title screen | App launch → title with JM character | `title_screen.dart` |
| B3-2 | World map | Stage selection with lock/unlock states | `world_map_screen.dart` |
| B3-3 | Stage intro | JM YouTube thumbnail + dialog | `stage_intro_screen.dart` |
| B3-4 | Puzzle screen | Routes to correct engine based on puzzle_type | `puzzle_screen.dart` |
| B3-5 | Result screen | Stars, score, next stage button | `result_screen.dart` |
| B3-6 | Collection | JM vlog gallery (unlocked by clearing stages) | `collection_screen.dart` |
| B3-7 | Progress | Save/load progress with SharedPreferences | `progress_service.dart` |
| B4-1 | AdMob setup | Interstitial between sub-stages, rewarded for hints | `ad_manager.dart` |
| B4-2 | IAP | Ad removal + full unlock package | `iap_manager.dart` |
| B4-3 | Audio | BGM + SFX integration | `audio_service.dart` |

---

## Integration Plan

### Integration Checklist

When Agent A delivers real assets, Agent B performs these steps:

```
1. □ Copy images to assets/{game_id}/images/{stage_id}/
2. □ Copy JSON files to assets/{game_id}/data/{stage_id}/
3. □ Copy game.json to assets/{game_id}/
4. □ Run JSON schema validation (automated test)
5. □ Launch app, play through all puzzles
6. □ Verify touch detection accuracy on each puzzle
7. □ Verify timer behavior
8. □ Verify hint highlights match answer regions
9. □ Check image loading performance
10. □ Test on both iOS and Android devices
```

### Schema Validation Test (Agent B should implement)

```dart
// test/schema_validation_test.dart
void main() {
  test('All puzzle JSONs conform to schema', () {
    final gameConfig = GameConfig.fromJson(loadJson('game.json'));
    
    for (final stage in gameConfig.stages) {
      for (final subId in stage.subStages) {
        final json = loadJson('data/${stage.stageId}/$subId.json');
        final puzzle = PuzzleData.fromJson(json);
        
        // Validate common fields
        expect(puzzle.puzzleType, isIn(['spot_difference', 'find_character', 'hidden_object', 'find_character_combo']));
        expect(puzzle.imageDimensions.width, greaterThan(0));
        expect(puzzle.imageDimensions.height, greaterThan(0));
        
        // Validate all image paths exist
        for (final path in puzzle.imagePaths) {
          expect(File('assets/jm_travel/$path').existsSync(), isTrue);
        }
        
        // Validate all regions are within image bounds
        for (final region in puzzle.allRegions) {
          expect(region.x + region.w, lessThanOrEqualTo(puzzle.imageDimensions.width));
          expect(region.y + region.h, lessThanOrEqualTo(puzzle.imageDimensions.height));
        }
      }
    }
  });
}
```

---

## MVP Scope (Phase 1 Launch)

| Item | Count |
|------|-------|
| Stages (countries) | 3 (Japan, Thailand, France) |
| Sub-stages per stage | 5 |
| Total puzzles | 15 |
| Puzzle types | 4 (spot diff, find char, hidden object, combo) |
| Languages | Korean (primary), English (secondary) |
| Monetization | AdMob interstitial + rewarded + IAP ad removal |
| Platform | iOS + Android |
| Asset delivery | Local bundle (no server) |
| Estimated app size | 80-120MB |

---

## Risk Register

| Risk | Impact | Probability | Mitigation |
|------|--------|-------------|------------|
| Super Grok style inconsistency across stages | Visual quality | Medium | Fix style anchor prompt, post-process color correction |
| Character compositing looks unnatural | Game quality | Medium | Color/brightness matching algorithm, manual touch-up as fallback |
| Image file size too large | App size bloat | Low | WebP compression at 80%, max 2048px, lazy loading |
| Touch detection feels inaccurate | User frustration | Medium | Generous hit_radius (40-50px), QA testing on multiple devices |
| JSON schema mismatch between agents | Integration delay | Low | Schema validation tests, dummy data development |
| App store rejection | Launch delay | Low | No real brand logos in images, original character IP |

---

## Summary: Who Does What

| Responsibility | Agent A | Agent B |
|----------------|---------|---------|
| Python pipeline code | ✅ | |
| Super Grok prompt engineering | ✅ | |
| Background removal / compositing | ✅ | |
| Spot difference generation | ✅ | |
| Admin tool (React) | ✅ | |
| Coordinate marking / QA | ✅ | |
| Final asset production (15 puzzles) | ✅ | |
| JSON export (contract-compliant) | ✅ | |
| Flutter project structure | | ✅ |
| Puzzle engine (3 types) | | ✅ |
| Touch detection / zoom / pan | | ✅ |
| Game UI (6 screens) | | ✅ |
| Data model / JSON parsing | | ✅ |
| AdMob / IAP integration | | ✅ |
| Progress persistence | | ✅ |
| Schema validation tests | | ✅ |
| Integration + final QA | Both | Both |