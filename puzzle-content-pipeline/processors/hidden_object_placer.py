"""
Hidden Object Placer
Place hidden items into cluttered background scenes with natural blending.
Agent A: Content Pipeline
"""

from pathlib import Path
from typing import List, Tuple, Optional
from PIL import Image, ImageEnhance, ImageFilter
import random
import json
import click


class HiddenItem:
    """Represents a hidden item placement."""
    def __init__(
        self,
        item_id: str,
        name_ko: str,
        name_en: str,
        x: int,
        y: int,
        w: int,
        h: int,
        hit_radius: int,
    ):
        self.item_id = item_id
        self.name_ko = name_ko
        self.name_en = name_en
        self.x = x
        self.y = y
        self.w = w
        self.h = h
        self.hit_radius = hit_radius

    def to_dict(self) -> dict:
        return {
            'id': self.item_id,
            'name_ko': self.name_ko,
            'name_en': self.name_en,
            'region': {'x': self.x, 'y': self.y, 'w': self.w, 'h': self.h},
            'hit_radius': self.hit_radius,
        }


def blend_item_into_background(
    item: Image.Image,
    background_brightness: float,
    blend_factor: float = 0.8,
) -> Image.Image:
    """
    Adjust item appearance to blend with background.

    Args:
        item: Item image with transparency
        background_brightness: Background average brightness (0-255)
        blend_factor: How much to blend (0.0-1.0, higher = more blended)

    Returns:
        Blended item image
    """
    result = item.copy()

    # Adjust brightness to match background
    from processors.compositor import calculate_brightness, adjust_brightness
    result = adjust_brightness(result, background_brightness)

    # Reduce opacity slightly for more natural look
    if result.mode == 'RGBA':
        alpha = result.split()[3]
        # Reduce alpha by blend_factor
        alpha = alpha.point(lambda p: int(p * blend_factor))
        result.putalpha(alpha)

    # Slight blur for softer edges
    if blend_factor > 0.5:
        result = result.filter(ImageFilter.GaussianBlur(radius=0.5))

    return result


def place_hidden_objects(
    background_path: str,
    item_paths: List[str],
    item_ids: List[str],
    item_names_ko: List[str],
    item_names_en: List[str],
    output_path: str,
    positions: Optional[List[Tuple[int, int]]] = None,
    scales: Optional[List[float]] = None,
    blend_factor: float = 0.8,
    metadata_path: Optional[str] = None,
) -> Tuple[str, List[HiddenItem]]:
    """
    Place multiple hidden items into a background scene.

    Args:
        background_path: Path to background image
        item_paths: List of item image paths (with transparency)
        item_ids: List of item IDs (e.g., "passport", "sunglasses")
        item_names_ko: List of Korean item names
        item_names_en: List of English item names
        output_path: Path to save result
        positions: List of (x, y) positions (auto if None)
        scales: List of scale factors (auto 0.3-0.5 if None)
        blend_factor: Blending intensity (0.0-1.0)
        metadata_path: Path to save item metadata JSON

    Returns:
        Tuple of (output_path, list of HiddenItem)
    """
    background_path = Path(background_path)
    output_path = Path(output_path)

    if not background_path.exists():
        raise FileNotFoundError(f"Background not found: {background_path}")

    output_path.parent.mkdir(parents=True, exist_ok=True)

    # Validate inputs
    num_items = len(item_paths)
    if len(item_ids) != num_items:
        raise ValueError("item_ids length must match item_paths")
    if len(item_names_ko) != num_items:
        raise ValueError("item_names_ko length must match item_paths")
    if len(item_names_en) != num_items:
        raise ValueError("item_names_en length must match item_paths")

    # Load background
    result = Image.open(background_path).convert('RGBA')

    # Calculate background brightness for blending
    from processors.compositor import calculate_brightness
    bg_brightness = calculate_brightness(result)

    # Default scales (make items relatively small)
    if scales is None:
        scales = [random.uniform(0.3, 0.5) for _ in range(num_items)]

    # Place each item
    hidden_items = []

    for i, (item_path, item_id, name_ko, name_en) in enumerate(
        zip(item_paths, item_ids, item_names_ko, item_names_en)
    ):
        item_path = Path(item_path)
        if not item_path.exists():
            print(f"⚠ Item not found: {item_path}, skipping")
            continue

        # Load and scale item
        item = Image.open(item_path).convert('RGBA')
        scale = scales[i] if i < len(scales) else 0.4
        new_w = int(item.width * scale)
        new_h = int(item.height * scale)
        item = item.resize((new_w, new_h), Image.Resampling.LANCZOS)

        # Blend item
        item = blend_item_into_background(item, bg_brightness, blend_factor)

        # Determine position
        if positions and i < len(positions):
            x, y = positions[i]
        else:
            # Random position
            max_x = result.width - new_w
            max_y = result.height - new_h
            if max_x <= 0 or max_y <= 0:
                print(f"⚠ Item {i+1} too large, skipping")
                continue
            x = random.randint(0, max_x)
            y = random.randint(0, max_y)

        # Composite
        result.paste(item, (x, y), item)

        # Calculate hit radius (slightly larger than item)
        hit_radius = int(max(new_w, new_h) / 2 * 1.2)

        hidden_item = HiddenItem(
            item_id, name_ko, name_en, x, y, new_w, new_h, hit_radius
        )
        hidden_items.append(hidden_item)

        print(f"✓ Placed {item_id} ({name_en}) at ({x}, {y}), size: {new_w}x{new_h}")

    # Convert to RGB for final output
    if result.mode == 'RGBA':
        rgb_result = Image.new('RGB', result.size, (255, 255, 255))
        rgb_result.paste(result, mask=result.split()[3])
        result = rgb_result

    result.save(output_path, format='PNG')
    print(f"\n✓ Placed {len(hidden_items)} hidden items")
    print(f"  Saved to: {output_path}")

    # Save metadata if requested
    if metadata_path:
        metadata_path = Path(metadata_path)
        metadata_path.parent.mkdir(parents=True, exist_ok=True)

        metadata = {
            'background': str(background_path),
            'output': str(output_path),
            'num_items': len(hidden_items),
            'items': [item.to_dict() for item in hidden_items],
        }

        with open(metadata_path, 'w', encoding='utf-8') as f:
            json.dump(metadata, f, indent=2, ensure_ascii=False)

        print(f"  Metadata: {metadata_path}")

    return str(output_path), hidden_items


@click.command()
@click.option('--background', '-b', required=True, help='Background image path')
@click.option('--item', '-i', multiple=True, required=True, help='Item image path')
@click.option('--id', 'item_ids', multiple=True, required=True, help='Item ID (e.g., passport)')
@click.option('--name-ko', multiple=True, required=True, help='Korean item name')
@click.option('--name-en', multiple=True, required=True, help='English item name')
@click.option('--output', '-o', required=True, help='Output image path')
@click.option('--position', '-p', type=(int, int), multiple=True, help='Item position (x y)')
@click.option('--scale', '-s', type=float, multiple=True, help='Item scale factor')
@click.option('--blend', default=0.8, help='Blend factor (0.0-1.0)')
@click.option('--metadata', '-m', help='Path to save metadata JSON')
@click.option('--seed', type=int, help='Random seed for reproducibility')
def main(
    background: str,
    item: tuple[str, ...],
    item_ids: tuple[str, ...],
    name_ko: tuple[str, ...],
    name_en: tuple[str, ...],
    output: str,
    position: tuple[Tuple[int, int], ...],
    scale: tuple[float, ...],
    blend: float,
    metadata: Optional[str],
    seed: Optional[int],
):
    """Place hidden objects into background with natural blending."""
    if seed is not None:
        random.seed(seed)

    try:
        item_list = list(item)
        id_list = list(item_ids)
        ko_list = list(name_ko)
        en_list = list(name_en)
        positions_list = list(position) if position else None
        scales_list = list(scale) if scale else None

        if len(id_list) != len(item_list):
            raise ValueError("Number of IDs must match number of items")
        if len(ko_list) != len(item_list):
            raise ValueError("Number of Korean names must match number of items")
        if len(en_list) != len(item_list):
            raise ValueError("Number of English names must match number of items")

        print(f"Placing {len(item_list)} hidden objects...")
        output_path, items = place_hidden_objects(
            background,
            item_list,
            id_list,
            ko_list,
            en_list,
            output,
            positions_list,
            scales_list,
            blend,
            metadata,
        )

        print(f"\n✓ Done!")
        print(f"  Items placed: {len(items)}")
    except Exception as e:
        print(f"\n✗ Error: {e}")
        raise click.Abort()


if __name__ == '__main__':
    main()
