"""
Spot Difference Generator
Generate modified images with 5 types of differences: color_shift, removed, added, mirror, shift.
Agent A: Content Pipeline
"""

from pathlib import Path
from typing import List, Tuple, Optional
from PIL import Image, ImageDraw, ImageEnhance, ImageOps
import random
import json
import click


class DifferenceRegion:
    """Represents a single difference region."""
    def __init__(self, x: int, y: int, w: int, h: int, diff_type: str, description: str):
        self.x = x
        self.y = y
        self.w = w
        self.h = h
        self.type = diff_type
        self.description = description

    def to_dict(self) -> dict:
        return {
            'region': {'x': self.x, 'y': self.y, 'w': self.w, 'h': self.h},
            'type': self.type,
            'description': self.description,
        }


def apply_color_shift(
    image: Image.Image,
    region: Tuple[int, int, int, int],
    hue_shift: float = 0.3,
) -> Image.Image:
    """
    Apply color shift to a region.

    Args:
        image: PIL Image
        region: (x, y, w, h) tuple
        hue_shift: Hue shift factor (0.0-1.0)

    Returns:
        Modified image
    """
    x, y, w, h = region
    result = image.copy()

    # Extract region
    region_img = result.crop((x, y, x + w, y + h))

    # Convert to HSV and shift hue
    if region_img.mode != 'RGB':
        region_img = region_img.convert('RGB')

    # Simple color shift using color enhancement
    enhancer = ImageEnhance.Color(region_img)
    region_img = enhancer.enhance(1.0 + hue_shift)

    # Paste back
    result.paste(region_img, (x, y))

    return result


def apply_remove(
    image: Image.Image,
    region: Tuple[int, int, int, int],
) -> Image.Image:
    """
    Remove an object by filling with surrounding colors.

    Args:
        image: PIL Image
        region: (x, y, w, h) tuple

    Returns:
        Modified image
    """
    x, y, w, h = region
    result = image.copy()

    # Get average color from surrounding pixels
    border = 5
    surround_x = max(0, x - border)
    surround_y = max(0, y - border)
    surround_w = min(result.width - surround_x, w + 2 * border)
    surround_h = min(result.height - surround_y, h + 2 * border)

    surround_img = result.crop((surround_x, surround_y,
                                surround_x + surround_w,
                                surround_y + surround_h))

    # Get average color
    surround_img = surround_img.resize((1, 1), Image.Resampling.LANCZOS)
    avg_color = surround_img.getpixel((0, 0))

    # Fill region with average color
    draw = ImageDraw.Draw(result)
    draw.rectangle([x, y, x + w, y + h], fill=avg_color)

    return result


def apply_mirror(
    image: Image.Image,
    region: Tuple[int, int, int, int],
) -> Image.Image:
    """
    Mirror (horizontally flip) a region.

    Args:
        image: PIL Image
        region: (x, y, w, h) tuple

    Returns:
        Modified image
    """
    x, y, w, h = region
    result = image.copy()

    # Extract and flip region
    region_img = result.crop((x, y, x + w, y + h))
    region_img = ImageOps.mirror(region_img)

    # Paste back
    result.paste(region_img, (x, y))

    return result


def apply_shift(
    image: Image.Image,
    region: Tuple[int, int, int, int],
    dx: int = 10,
    dy: int = 10,
) -> Image.Image:
    """
    Shift an object's position slightly.

    Args:
        image: PIL Image
        region: (x, y, w, h) tuple
        dx: X shift in pixels
        dy: Y shift in pixels

    Returns:
        Modified image
    """
    x, y, w, h = region
    result = image.copy()

    # Extract region
    region_img = result.crop((x, y, x + w, y + h))

    # Fill original position
    draw = ImageDraw.Draw(result)
    surround_img = result.crop((max(0, x-5), max(0, y-5),
                                min(result.width, x+w+5),
                                min(result.height, y+h+5)))
    surround_img = surround_img.resize((1, 1), Image.Resampling.LANCZOS)
    avg_color = surround_img.getpixel((0, 0))
    draw.rectangle([x, y, x + w, y + h], fill=avg_color)

    # Paste at new position
    new_x = max(0, min(result.width - w, x + dx))
    new_y = max(0, min(result.height - h, y + dy))
    result.paste(region_img, (new_x, new_y))

    return result


def apply_add(
    image: Image.Image,
    region: Tuple[int, int, int, int],
    item_image: Optional[Image.Image] = None,
) -> Image.Image:
    """
    Add a new object to the scene.

    Args:
        image: PIL Image
        region: (x, y, w, h) tuple for placement
        item_image: Image to add (simple shape if None)

    Returns:
        Modified image
    """
    x, y, w, h = region
    result = image.copy()

    if item_image is None:
        # Create a simple colored rectangle
        draw = ImageDraw.Draw(result)
        color = (random.randint(100, 255),
                random.randint(100, 255),
                random.randint(100, 255))
        draw.rectangle([x, y, x + w, y + h], fill=color, outline=(0, 0, 0))
    else:
        # Resize and paste provided image
        item_image = item_image.resize((w, h), Image.Resampling.LANCZOS)
        if item_image.mode == 'RGBA':
            result.paste(item_image, (x, y), item_image)
        else:
            result.paste(item_image, (x, y))

    return result


def generate_spot_differences(
    input_path: str,
    output_path: str,
    num_differences: int = 5,
    regions: Optional[List[Tuple[int, int, int, int]]] = None,
    diff_types: Optional[List[str]] = None,
    metadata_path: Optional[str] = None,
) -> Tuple[str, List[DifferenceRegion]]:
    """
    Generate spot-the-difference image with multiple differences.

    Args:
        input_path: Path to original image
        output_path: Path to save modified image
        num_differences: Number of differences to create
        regions: List of (x, y, w, h) regions (auto-generated if None)
        diff_types: List of difference types (random if None)
        metadata_path: Path to save difference metadata JSON

    Returns:
        Tuple of (output_path, list of DifferenceRegion)
    """
    input_path = Path(input_path)
    output_path = Path(output_path)

    if not input_path.exists():
        raise FileNotFoundError(f"Input file not found: {input_path}")

    output_path.parent.mkdir(parents=True, exist_ok=True)

    # Load image
    image = Image.open(input_path)
    if image.mode != 'RGB':
        image = image.convert('RGB')

    # Auto-generate regions if not provided
    if regions is None:
        regions = []
        for _ in range(num_differences):
            w = random.randint(40, 100)
            h = random.randint(40, 100)
            x = random.randint(0, image.width - w)
            y = random.randint(0, image.height - h)
            regions.append((x, y, w, h))

    # Auto-generate diff types if not provided
    if diff_types is None:
        available_types = ['color_shift', 'removed', 'mirror', 'shift', 'added']
        diff_types = [random.choice(available_types) for _ in range(num_differences)]

    # Apply differences
    modified = image.copy()
    difference_regions = []

    for i, (region, diff_type) in enumerate(zip(regions, diff_types), 1):
        print(f"  Applying {diff_type} at {region}")

        if diff_type == 'color_shift':
            modified = apply_color_shift(modified, region, hue_shift=0.5)
            desc = f"Color changed {i}"
        elif diff_type == 'removed':
            modified = apply_remove(modified, region)
            desc = f"Object removed {i}"
        elif diff_type == 'mirror':
            modified = apply_mirror(modified, region)
            desc = f"Object mirrored {i}"
        elif diff_type == 'shift':
            dx = random.randint(10, 30)
            dy = random.randint(10, 30)
            modified = apply_shift(modified, region, dx, dy)
            desc = f"Object moved {i}"
        elif diff_type == 'added':
            modified = apply_add(modified, region)
            desc = f"Object added {i}"
        else:
            raise ValueError(f"Unknown difference type: {diff_type}")

        diff_region = DifferenceRegion(
            region[0], region[1], region[2], region[3],
            diff_type, desc
        )
        difference_regions.append(diff_region)

    # Save modified image
    modified.save(output_path, format='PNG')
    print(f"✓ Generated {num_differences} differences")
    print(f"  Saved to: {output_path}")

    # Save metadata if requested
    if metadata_path:
        metadata_path = Path(metadata_path)
        metadata_path.parent.mkdir(parents=True, exist_ok=True)

        metadata = {
            'original': str(input_path),
            'modified': str(output_path),
            'num_differences': num_differences,
            'differences': [dr.to_dict() for dr in difference_regions],
        }

        with open(metadata_path, 'w', encoding='utf-8') as f:
            json.dump(metadata, f, indent=2, ensure_ascii=False)

        print(f"  Metadata: {metadata_path}")

    return str(output_path), difference_regions


@click.command()
@click.option('--input', '-i', required=True, help='Input image path')
@click.option('--output', '-o', required=True, help='Output image path')
@click.option('--num', '-n', default=5, help='Number of differences to create')
@click.option('--metadata', '-m', help='Path to save metadata JSON')
@click.option('--seed', type=int, help='Random seed for reproducibility')
def main(input: str, output: str, num: int, metadata: Optional[str], seed: Optional[int]):
    """Generate spot-the-difference image with automated differences."""
    if seed is not None:
        random.seed(seed)

    try:
        print(f"Generating {num} differences...")
        output_path, regions = generate_spot_differences(
            input, output, num, metadata_path=metadata
        )
        print(f"\n✓ Done!")
        print(f"  Original: {input}")
        print(f"  Modified: {output_path}")
        print(f"  Differences: {len(regions)}")
    except Exception as e:
        print(f"\n✗ Error: {e}")
        raise click.Abort()


if __name__ == '__main__':
    main()
