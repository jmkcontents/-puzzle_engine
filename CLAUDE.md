# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Critical Rules

### CLAUDE.md Updates
**IMPORTANT**: After making any updates to this CLAUDE.md file, you MUST create a git commit immediately.

```bash
git add CLAUDE.md
git commit -m "Update CLAUDE.md: [brief description of changes]

Co-Authored-By: Claude Sonnet 4.5 <noreply@anthropic.com>"
```

## Project Overview

**Project Name**: Picture Puzzle Game Engine

**Phase 1 Product**: "Find JM!" — A travel YouTuber-themed picture puzzle game

**Long-term Goal**: Reusable picture puzzle game production engine

**Puzzle Types**:
- Spot the Difference
- Hidden Object
- Find the Character (Where's Waldo style)
- Combined (Boss stages)

**Technology Stack**:
- **Flutter** (iOS/Android app)
- **Python** (content pipeline: rembg, Pillow, compositing)
- **React** (admin tool: coordinate marking, QA)
- **Super Grok** (AI image generation)

## Development Commands

### Agent A: Python Content Pipeline

```bash
# Setup
cd puzzle-content-pipeline
pip install -r requirements.txt

# Run pipeline
python pipeline.py process --game jm_travel --stage japan

# Run background removal
python processors/background_remover.py --input raw_assets/characters/jm.png

# Generate spot differences
python processors/spot_diff_generator.py --input scene.png --output modified.png
```

### Agent A: React Admin Tool

```bash
# Setup
cd admin-tool
npm install

# Run dev server
npm run dev

# Build for production
npm run build
```

### Agent B: Flutter App

```bash
# Setup
cd flutter-app
flutter pub get

# Run on device/simulator
flutter run

# Run tests
flutter test

# Run specific test
flutter test test/schema_validation_test.dart

# Build for release
flutter build apk --release  # Android
flutter build ios --release  # iOS
```

## Architecture

### High-Level System Flow

```
Super Grok → Content Pipeline → Admin Tool → Flutter App
(manual)     (Python)           (React)       (iOS/Android)
             - bg removal       - coord mark  - gameplay
             - compositing      - QA/preview  - ads/IAP
             - spot diff gen                  - progress
```

### Parallel Development Strategy

**Agent A**: Content Pipeline + Admin Tool
- Python processors (background removal, compositing, spot-diff generation)
- React admin tool (coordinate marking, preview, JSON export)
- Asset production for all stages
- **Output**: Puzzle images + JSON files conforming to interface contract

**Agent B**: Flutter App
- Puzzle engines (3 types + combo)
- Game UI (6 screens)
- Monetization (AdMob, IAP)
- **Input**: Puzzle images + JSON files from Agent A
- **Development**: Uses dummy data until Agent A assets ready

### Critical Interface Contract

**All data exchange through JSON + images**:
- Coordinates: Pixel-based (from original image dimensions)
- Asset structure: `assets/{game_id}/images/{stage_id}/` + `data/{stage_id}/`
- JSON schemas: `game.json`, `sub1.json` - `sub5.json` per stage
- Puzzle types: `spot_difference`, `find_character`, `hidden_object`, `find_character_combo`

See `development_plan.md` for complete JSON schemas and interface contract.

### Directory Structure (Multi-repo)

```
puzzle_engine/                    # This planning repo
├── CLAUDE.md
├── development_plan.md           # Complete spec
└── .claude/

puzzle-content-pipeline/          # Agent A - Python
├── processors/
│   ├── background_remover.py
│   ├── compositor.py
│   ├── spot_diff_generator.py
│   └── hidden_object_placer.py
├── pipeline.py
└── output/

admin-tool/                       # Agent A - React
├── src/
│   ├── components/
│   │   ├── ImageCanvas.jsx
│   │   ├── RegionEditor.jsx
│   │   └── JSONExporter.jsx
│   └── App.jsx

flutter-app/                      # Agent B - Flutter
├── lib/
│   ├── core/                     # Reusable engine
│   │   ├── engine/
│   │   │   ├── spot_difference_engine.dart
│   │   │   ├── hidden_object_engine.dart
│   │   │   └── find_character_engine.dart
│   │   ├── models/
│   │   ├── services/
│   │   └── widgets/
│   ├── games/jm_travel/          # Game-specific
│   │   ├── screens/
│   │   └── widgets/
│   └── monetization/
└── assets/jm_travel/
    ├── game.json
    ├── images/{stage_id}/
    └── data/{stage_id}/
```

## Development Guidelines

### Interface Contract Rules (CRITICAL)

**The interface contract in `development_plan.md` is binding**:
- Agent A and Agent B must agree on JSON schemas BEFORE starting work
- Agent B develops with dummy data matching exact schemas
- Never change coordinate system (pixel-based) without mutual agreement
- All image paths must match exact naming conventions

### Code Style

**Python (Agent A)**:
- Use type hints
- Follow PEP 8
- Document all processor functions with input/output specs

**React (Agent A)**:
- Functional components + hooks
- Canvas API for image manipulation
- Export JSON matching schemas exactly

**Flutter (Agent B)**:
- Follow Flutter style guide
- Separate core engine (reusable) from game-specific code
- Use `freezed` for immutable models
- Coordinate conversion: `displayCoord = pixelCoord * (displaySize / originalSize)`

### Testing Requirements

**Agent A**:
- Test all JSON exports validate against schemas
- Visual QA in admin tool before delivery

**Agent B**:
- Implement `schema_validation_test.dart` (see development_plan.md)
- Test touch detection on real devices (not just simulator)
- Verify coordinate mapping at multiple zoom levels

### Git Workflow

- Commit CLAUDE.md changes immediately after updates
- Use conventional commits: `feat:`, `fix:`, `docs:`, `refactor:`
- Agent A and Agent B work in separate repos, integrate via asset delivery

## Important Notes

### MVP Scope
- 3 stages (Japan, Thailand, France) × 5 sub-stages = 15 puzzles
- 4 puzzle types (3 base + 1 combo for boss stages)
- Korean primary, English secondary
- Local asset bundle (no server in Phase 1)

### Critical Dependencies
- **Agent B depends on Agent A** for final assets, but can develop in parallel with dummy data
- Interface contract must be locked before parallel work begins
- Integration happens Week 5-6 (see development_plan.md timeline)

### Schema Validation is Mandatory
Agent B must implement schema validation tests that verify:
- All JSON files conform to exact schemas
- All image paths exist
- All regions are within image bounds
- All required fields are present

### Risk Awareness
- Touch detection accuracy: Use generous `hit_radius` (40-50px)
- Image file size: WebP at 80% quality, max 2048px longest edge
- Super Grok style consistency: Fix prompt anchors, test color correction
- Coordinate mapping errors: Test at multiple zoom levels on real devices
