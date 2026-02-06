import 'package:flutter_test/flutter_test.dart';
import 'package:puzzle_app/core/models/spot_difference_data.dart';
import 'package:puzzle_app/core/models/find_character_data.dart';
import 'package:puzzle_app/core/models/hidden_object_data.dart';
import 'package:puzzle_app/core/engine/spot_difference_engine.dart';
import 'package:puzzle_app/core/engine/find_character_engine.dart';
import 'package:puzzle_app/core/engine/hidden_object_engine.dart';

void main() {
  group('Spot Difference Engine Integration', () {
    test('should parse JSON and handle touches correctly', () {
      final json = {
        'sub_stage_id': 'sub2',
        'stage_id': 'japan',
        'game_id': 'jm_travel',
        'puzzle_type': 'spot_difference',
        'difficulty': 'normal',
        'time_limit_seconds': 120,
        'images': {
          'original': 'images/japan/sub2_spotdiff_original.webp',
          'modified': 'images/japan/sub2_spotdiff_modified.webp',
        },
        'image_dimensions': {'width': 1024, 'height': 1366},
        'answers': [
          {
            'id': 1,
            'region': {'x': 120, 'y': 50, 'w': 60, 'h': 70},
            'hit_radius': 40,
            'type': 'color_shift',
            'description_ko': '등불 색상 변경',
            'description_en': 'Lantern color changed',
          },
          {
            'id': 2,
            'region': {'x': 300, 'y': 200, 'w': 60, 'h': 80},
            'hit_radius': 45,
            'type': 'removed',
            'description_ko': '마네키네코 제거',
            'description_en': 'Lucky cat removed',
          },
        ],
        'hints': [],
      };

      final engine = SpotDifferenceEngine();
      engine.initialize(json);
      engine.setScale(1.0, 1.0);

      expect(engine.isCompleted(), false);
      expect(engine.getProgress(), 0.0);
      expect(engine.totalCount, 2);

      // Hit first answer
      final hit1 = engine.handleTouch(150.0, 85.0);
      expect(hit1, true);
      expect(engine.foundCount, 1);
      expect(engine.getProgress(), 0.5);

      // Hit second answer
      final hit2 = engine.handleTouch(330.0, 240.0);
      expect(hit2, true);
      expect(engine.foundCount, 2);
      expect(engine.getProgress(), 1.0);
      expect(engine.isCompleted(), true);
    });
  });

  group('Find Character Engine Integration', () {
    test('should find character and reject decoys', () {
      final json = {
        'sub_stage_id': 'sub1',
        'stage_id': 'japan',
        'game_id': 'jm_travel',
        'puzzle_type': 'find_character',
        'difficulty': 'easy',
        'time_limit_seconds': null,
        'images': {'scene': 'images/japan/sub1_findchar.webp'},
        'image_dimensions': {'width': 1536, 'height': 2048},
        'character': {
          'name': 'JM',
          'region': {'x': 680, 'y': 920, 'w': 55, 'h': 80},
          'hit_radius': 50,
        },
        'decoys': [
          {
            'id': 1,
            'description': 'Red jacket tourist',
            'region': {'x': 200, 'y': 600, 'w': 50, 'h': 75},
          },
        ],
        'zoom': {'min_scale': 1.0, 'max_scale': 4.0, 'initial_scale': 1.0},
        'hints': [],
      };

      final engine = FindCharacterEngine();
      engine.initialize(json);
      engine.setScale(1.0, 1.0);

      expect(engine.isCompleted(), false);

      // Hit decoy - should return false
      final hitDecoy = engine.handleTouch(225.0, 637.0);
      expect(hitDecoy, false);
      expect(engine.isCompleted(), false);

      // Hit character - should return true
      final hitChar = engine.handleTouch(707.0, 960.0);
      expect(hitChar, true);
      expect(engine.isCompleted(), true);
      expect(engine.getProgress(), 1.0);
    });
  });

  group('Hidden Object Engine Integration', () {
    test('should find multiple items', () {
      final json = {
        'sub_stage_id': 'sub3',
        'stage_id': 'japan',
        'game_id': 'jm_travel',
        'puzzle_type': 'hidden_object',
        'difficulty': 'normal',
        'time_limit_seconds': 90,
        'images': {'scene': 'images/japan/sub3_hidden.webp'},
        'image_dimensions': {'width': 1024, 'height': 1366},
        'items': [
          {
            'id': 'passport',
            'name_ko': '여권',
            'name_en': 'Passport',
            'region': {'x': 450, 'y': 800, 'w': 35, 'h': 45},
            'hit_radius': 35,
          },
          {
            'id': 'sunglasses',
            'name_ko': '선글라스',
            'name_en': 'Sunglasses',
            'region': {'x': 120, 'y': 350, 'w': 40, 'h': 20},
            'hit_radius': 30,
          },
        ],
        'hints': [],
      };

      final engine = HiddenObjectEngine();
      engine.initialize(json);
      engine.setScale(1.0, 1.0);

      expect(engine.isCompleted(), false);
      expect(engine.totalCount, 2);

      // Find passport
      final hit1 = engine.handleTouch(467.0, 822.0);
      expect(hit1, true);
      expect(engine.foundCount, 1);
      expect(engine.isItemFound('passport'), true);
      expect(engine.getProgress(), 0.5);

      // Find sunglasses
      final hit2 = engine.handleTouch(140.0, 360.0);
      expect(hit2, true);
      expect(engine.foundCount, 2);
      expect(engine.isItemFound('sunglasses'), true);
      expect(engine.getProgress(), 1.0);
      expect(engine.isCompleted(), true);
    });
  });
}
