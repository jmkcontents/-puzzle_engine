"""
Character Compositor
Composite characters onto background scenes with automatic color/brightness matching.
Agent A: Content Pipeline
"""

from pathlib import Path
from typing import Optional, Tuple
from PIL import Image, ImageEnhance, ImageStat
import random
import click


def calculate_brightness(image: Image.Image) -> float:
    """
    Calculate average brightness of an image.

    Args:
        image: PIL Image

    Returns:
        Brightness value (0-255)
    """
    grayscale = image.convert('L')
    stat = ImageStat.Stat(grayscale)
    return stat.mean[0]


def adjust_brightness(image: Image.Image, target_brightness: float) -> Image.Image:
    """
    Adjust image brightness to match target.

    Args:
        image: PIL Image
        target_brightness: Target brightness (0-255)

    Returns:
        Brightness-adjusted image
    """
    current_brightness = calculate_brightness(image)
    if current_brightness == 0:
        return image

    factor = target_brightness / current_brightness
    # Clamp factor to reasonable range
    factor = max(0.5, min(factor, 2.0))

    enhancer = ImageEnhance.Brightness(image)
    return enhancer.enhance(factor)


def composite_character(
    background_path: str,
    character_path: str,
    output_path: str,
    position: Optional[Tuple[int, int]] = None,
    scale: float = 1.0,
    match_brightness: bool = True,
    match_color: bool = False,
) -> str:
    """
    Composite character onto background with automatic matching.

    Args:
        background_path: Path to background image
        character_path: Path to character image (with transparency)
        output_path: Path to save composited image
        position: (x, y) tuple for character placement (random if None)
        scale: Scale factor for character (1.0 = 100%)
        match_brightness: Adjust character brightness to match background
        match_color: Adjust character color temperature (not implemented)

    Returns:
        Path to output image
    """
    background_path = Path(background_path)
    character_path = Path(character_path)
    output_path = Path(output_path)

    if not background_path.exists():
        raise FileNotFoundError(f"Background not found: {background_path}")
    if not character_path.exists():
        raise FileNotFoundError(f"Character not found: {character_path}")

    output_path.parent.mkdir(parents=True, exist_ok=True)

    # Load images
    background = Image.open(background_path).convert('RGBA')
    character = Image.open(character_path).convert('RGBA')

    # Scale character if needed
    if scale != 1.0:
        new_size = (int(character.width * scale), int(character.height * scale))
        character = character.resize(new_size, Image.Resampling.LANCZOS)

    # Match brightness
    if match_brightness:
        bg_brightness = calculate_brightness(background)
        character = adjust_brightness(character, bg_brightness)

    # Determine position
    if position is None:
        # Random position ensuring character fits
        max_x = background.width - character.width
        max_y = background.height - character.height
        if max_x <= 0 or max_y <= 0:
            raise ValueError("Character is larger than background")
        position = (
            random.randint(0, max_x),
            random.randint(0, max_y),
        )

    # Composite
    result = background.copy()
    result.paste(character, position, character)

    # Convert to RGB for final output
    if result.mode == 'RGBA':
        rgb_result = Image.new('RGB', result.size, (255, 255, 255))
        rgb_result.paste(result, mask=result.split()[3])
        result = rgb_result

    result.save(output_path, format='PNG')

    print(f"✓ Composited character at {position}")
    print(f"  Background: {background.size}")
    print(f"  Character: {character.size}")
    print(f"  Output: {output_path}")

    return str(output_path)


def composite_multiple_characters(
    background_path: str,
    character_paths: list[str],
    output_path: str,
    positions: Optional[list[Tuple[int, int]]] = None,
    scales: Optional[list[float]] = None,
    match_brightness: bool = True,
) -> str:
    """
    Composite multiple characters onto a background.

    Args:
        background_path: Path to background image
        character_paths: List of character image paths
        output_path: Path to save composited image
        positions: List of (x, y) positions (auto if None)
        scales: List of scale factors (all 1.0 if None)
        match_brightness: Adjust character brightness

    Returns:
        Path to output image
    """
    background_path = Path(background_path)
    output_path = Path(output_path)

    if not background_path.exists():
        raise FileNotFoundError(f"Background not found: {background_path}")

    output_path.parent.mkdir(parents=True, exist_ok=True)

    # Load background
    result = Image.open(background_path).convert('RGBA')
    bg_brightness = calculate_brightness(result) if match_brightness else None

    # Default scales
    if scales is None:
        scales = [1.0] * len(character_paths)

    # Process each character
    for i, char_path in enumerate(character_paths):
        char_path = Path(char_path)
        if not char_path.exists():
            print(f"⚠ Character not found: {char_path}, skipping")
            continue

        # Load and scale character
        character = Image.open(char_path).convert('RGBA')
        scale = scales[i] if i < len(scales) else 1.0
        if scale != 1.0:
            new_size = (int(character.width * scale), int(character.height * scale))
            character = character.resize(new_size, Image.Resampling.LANCZOS)

        # Match brightness
        if match_brightness and bg_brightness:
            character = adjust_brightness(character, bg_brightness)

        # Determine position
        if positions and i < len(positions):
            pos = positions[i]
        else:
            # Random non-overlapping position (simplified)
            max_x = result.width - character.width
            max_y = result.height - character.height
            if max_x <= 0 or max_y <= 0:
                print(f"⚠ Character {i+1} too large, skipping")
                continue
            pos = (random.randint(0, max_x), random.randint(0, max_y))

        # Composite
        result.paste(character, pos, character)
        print(f"✓ Placed character {i+1}/{len(character_paths)} at {pos}")

    # Convert to RGB
    if result.mode == 'RGBA':
        rgb_result = Image.new('RGB', result.size, (255, 255, 255))
        rgb_result.paste(result, mask=result.split()[3])
        result = rgb_result

    result.save(output_path, format='PNG')
    print(f"\n✓ Saved: {output_path}")

    return str(output_path)


@click.command()
@click.option('--background', '-b', required=True, help='Background image path')
@click.option('--character', '-c', multiple=True, required=True, help='Character image path(s)')
@click.option('--output', '-o', required=True, help='Output image path')
@click.option('--position', '-p', type=(int, int), multiple=True, help='Character position (x y)')
@click.option('--scale', '-s', type=float, multiple=True, help='Character scale factor')
@click.option('--no-brightness', is_flag=True, help='Disable brightness matching')
def main(
    background: str,
    character: tuple[str, ...],
    output: str,
    position: tuple[Tuple[int, int], ...],
    scale: tuple[float, ...],
    no_brightness: bool,
):
    """Composite character(s) onto background with automatic matching."""
    try:
        character_list = list(character)
        positions_list = list(position) if position else None
        scales_list = list(scale) if scale else None
        match_brightness = not no_brightness

        if len(character_list) == 1 and (not positions_list or len(positions_list) <= 1):
            # Single character
            pos = positions_list[0] if positions_list else None
            scl = scales_list[0] if scales_list else 1.0
            result = composite_character(
                background,
                character_list[0],
                output,
                pos,
                scl,
                match_brightness,
            )
        else:
            # Multiple characters
            result = composite_multiple_characters(
                background,
                character_list,
                output,
                positions_list,
                scales_list,
                match_brightness,
            )

        print(f"\n✓ Done: {result}")
    except Exception as e:
        print(f"\n✗ Error: {e}")
        raise click.Abort()


if __name__ == '__main__':
    main()
