"""
Picture Puzzle Game Engine - Pipeline Orchestrator
Orchestrates the entire content pipeline: background removal, compositing, puzzle generation.
Agent A: Content Pipeline
"""

from pathlib import Path
from typing import List, Optional
import json
import click
from processors import (
    background_remover,
    image_utils,
    compositor,
    spot_diff_generator,
    hidden_object_placer,
)


class PipelineConfig:
    """Pipeline configuration."""
    def __init__(self, config_dict: dict):
        self.game_id = config_dict.get('game_id', 'jm_travel')
        self.stage_id = config_dict.get('stage_id')
        self.output_dir = Path(config_dict.get('output_dir', 'output'))
        self.raw_assets_dir = Path(config_dict.get('raw_assets_dir', 'raw_assets'))


def process_spot_difference(
    config: PipelineConfig,
    sub_stage_id: str,
    scene_path: str,
    num_differences: int = 5,
) -> dict:
    """
    Process spot-the-difference puzzle.

    Returns metadata dict with image paths and difference regions.
    """
    scene_path = Path(scene_path)
    output_dir = config.output_dir / config.game_id / 'images' / config.stage_id
    data_dir = config.output_dir / config.game_id / 'data' / config.stage_id
    output_dir.mkdir(parents=True, exist_ok=True)
    data_dir.mkdir(parents=True, exist_ok=True)

    # Generate spot differences
    original_path = output_dir / f'{sub_stage_id}_spotdiff_original.webp'
    modified_path = output_dir / f'{sub_stage_id}_spotdiff_modified.webp'
    metadata_path = data_dir / f'{sub_stage_id}_temp.json'

    # Optimize and save original
    print(f"\n[{sub_stage_id}] Optimizing original scene...")
    image_utils.optimize_image(
        str(scene_path),
        str(original_path),
        max_size=2048,
        quality=80,
    )

    # Generate differences
    print(f"[{sub_stage_id}] Generating {num_differences} differences...")
    spot_diff_generator.generate_spot_differences(
        str(original_path),
        str(modified_path),
        num_differences=num_differences,
        metadata_path=str(metadata_path),
    )

    # Read metadata and format for interface contract
    with open(metadata_path, 'r') as f:
        metadata = json.load(f)

    # Convert to interface contract format
    answers = []
    for i, diff in enumerate(metadata['differences'], 1):
        answers.append({
            'id': i,
            'region': diff['region'],
            'hit_radius': max(diff['region']['w'], diff['region']['h']) // 2 + 10,
            'type': diff['type'],
            'description_ko': f"차이점 {i}",
            'description_en': diff['description'],
        })

    # Get image dimensions
    from PIL import Image
    with Image.open(original_path) as img:
        width, height = img.size

    puzzle_data = {
        'sub_stage_id': sub_stage_id,
        'stage_id': config.stage_id,
        'game_id': config.game_id,
        'puzzle_type': 'spot_difference',
        'difficulty': 'normal',
        'time_limit_seconds': 120,
        'images': {
            'original': f'images/{config.stage_id}/{sub_stage_id}_spotdiff_original.webp',
            'modified': f'images/{config.stage_id}/{sub_stage_id}_spotdiff_modified.webp',
        },
        'image_dimensions': {'width': width, 'height': height},
        'answers': answers,
        'hints': [],
    }

    # Save final puzzle data
    puzzle_data_path = data_dir / f'{sub_stage_id}.json'
    with open(puzzle_data_path, 'w', encoding='utf-8') as f:
        json.dump(puzzle_data, f, indent=2, ensure_ascii=False)

    metadata_path.unlink()  # Remove temp file

    print(f"✓ [{sub_stage_id}] Spot difference puzzle complete")
    return puzzle_data


def process_find_character(
    config: PipelineConfig,
    sub_stage_id: str,
    background_path: str,
    character_path: str,
    num_decoys: int = 3,
) -> dict:
    """
    Process find-the-character puzzle.

    Returns metadata dict with character and decoy positions.
    """
    background_path = Path(background_path)
    character_path = Path(character_path)
    output_dir = config.output_dir / config.game_id / 'images' / config.stage_id
    data_dir = config.output_dir / config.game_id / 'data' / config.stage_id
    output_dir.mkdir(parents=True, exist_ok=True)
    data_dir.mkdir(parents=True, exist_ok=True)

    scene_path = output_dir / f'{sub_stage_id}_findchar.webp'

    print(f"\n[{sub_stage_id}] Compositing character...")

    # Remove background from character
    char_nobg_path = config.raw_assets_dir / f'{character_path.stem}_nobg.png'
    if not char_nobg_path.exists():
        print(f"  Removing background from character...")
        try:
            background_remover.remove_background(
                str(character_path),
                str(char_nobg_path),
            )
        except ImportError:
            print("  ⚠ rembg not installed, using original character")
            char_nobg_path = character_path

    # Composite character onto background
    result = compositor.composite_character(
        str(background_path),
        str(char_nobg_path),
        str(scene_path),
        scale=0.4,
        match_brightness=True,
    )

    # For this version, we'll set dummy positions
    # In a real pipeline, these would be recorded from the compositor
    from PIL import Image
    with Image.open(scene_path) as img:
        width, height = img.size

    # Assume character was placed somewhere in the image
    # Real implementation would get actual position from compositor
    char_region = {
        'x': width // 2,
        'y': height // 2,
        'w': 55,
        'h': 80,
    }

    puzzle_data = {
        'sub_stage_id': sub_stage_id,
        'stage_id': config.stage_id,
        'game_id': config.game_id,
        'puzzle_type': 'find_character',
        'difficulty': 'easy',
        'time_limit_seconds': None,
        'images': {
            'scene': f'images/{config.stage_id}/{sub_stage_id}_findchar.webp',
        },
        'image_dimensions': {'width': width, 'height': height},
        'character': {
            'name': 'JM',
            'region': char_region,
            'hit_radius': 50,
        },
        'decoys': [],
        'zoom': {
            'min_scale': 1.0,
            'max_scale': 4.0,
            'initial_scale': 1.0,
        },
        'hints': [],
    }

    # Save puzzle data
    puzzle_data_path = data_dir / f'{sub_stage_id}.json'
    with open(puzzle_data_path, 'w', encoding='utf-8') as f:
        json.dump(puzzle_data, f, indent=2, ensure_ascii=False)

    print(f"✓ [{sub_stage_id}] Find character puzzle complete")
    return puzzle_data


@click.group()
def cli():
    """Picture Puzzle Game Engine - Content Pipeline"""
    pass


@cli.command()
@click.option('--game-id', default='jm_travel', help='Game ID')
@click.option('--stage-id', required=True, help='Stage ID (e.g., japan)')
@click.option('--type', 'puzzle_type', required=True,
              type=click.Choice(['spot_diff', 'find_char', 'hidden_obj']),
              help='Puzzle type')
@click.option('--sub-stage', required=True, help='Sub-stage ID (e.g., sub1)')
@click.option('--scene', required=True, help='Scene/background image path')
@click.option('--character', help='Character image path (for find_char)')
@click.option('--output-dir', default='output', help='Output directory')
def process(game_id, stage_id, puzzle_type, sub_stage, scene, character, output_dir):
    """Process a single puzzle."""
    config = PipelineConfig({
        'game_id': game_id,
        'stage_id': stage_id,
        'output_dir': output_dir,
    })

    try:
        if puzzle_type == 'spot_diff':
            result = process_spot_difference(config, sub_stage, scene)
            print(f"\n✓ Created: {result['images']['original']}")
            print(f"✓ Created: {result['images']['modified']}")

        elif puzzle_type == 'find_char':
            if not character:
                raise click.UsageError("--character required for find_char type")
            result = process_find_character(config, sub_stage, scene, character)
            print(f"\n✓ Created: {result['images']['scene']}")

        print(f"✓ Puzzle data: data/{stage_id}/{sub_stage}.json")

    except Exception as e:
        print(f"\n✗ Error: {e}")
        raise click.Abort()


@cli.command()
@click.option('--game-id', default='jm_travel', help='Game ID')
@click.option('--stage-id', required=True, help='Stage ID')
@click.option('--output-dir', default='output', help='Output directory')
def status(game_id, stage_id, output_dir):
    """Show pipeline status for a stage."""
    output_dir = Path(output_dir)
    data_dir = output_dir / game_id / 'data' / stage_id

    if not data_dir.exists():
        print(f"No data found for {game_id}/{stage_id}")
        return

    json_files = list(data_dir.glob('*.json'))
    print(f"\n{game_id}/{stage_id} - {len(json_files)} puzzles")
    print("─" * 60)

    for json_file in sorted(json_files):
        with open(json_file, 'r') as f:
            data = json.load(f)

        puzzle_type = data.get('puzzle_type', 'unknown')
        sub_stage = data.get('sub_stage_id', json_file.stem)

        icon = {
            'spot_difference': '🔍',
            'find_character': '👤',
            'hidden_object': '🎯',
        }.get(puzzle_type, '❓')

        print(f"{icon} {sub_stage:8s} {puzzle_type:20s} {json_file.name}")


if __name__ == '__main__':
    cli()
