"""
Image Utilities
WebP conversion, optimization, and image manipulation utilities.
Agent A: Content Pipeline
"""

from pathlib import Path
from typing import Optional, Tuple
from PIL import Image
import click


def optimize_image(
    input_path: str,
    output_path: Optional[str] = None,
    max_size: int = 2048,
    quality: int = 80,
    format: str = 'WEBP',
) -> str:
    """
    Optimize image: resize, compress, and convert to WebP.

    Args:
        input_path: Path to input image
        output_path: Path to save output (auto-generated if None)
        max_size: Maximum dimension (width or height) in pixels
        quality: WebP quality (1-100, recommended 80)
        format: Output format (WEBP, PNG, JPEG)

    Returns:
        Path to optimized image
    """
    input_path = Path(input_path)
    if not input_path.exists():
        raise FileNotFoundError(f"Input file not found: {input_path}")

    # Auto-generate output path
    if output_path is None:
        ext = '.webp' if format == 'WEBP' else f'.{format.lower()}'
        output_path = input_path.parent / f"{input_path.stem}_optimized{ext}"
    else:
        output_path = Path(output_path)

    output_path.parent.mkdir(parents=True, exist_ok=True)

    # Load and process image
    with Image.open(input_path) as img:
        # Preserve alpha channel for transparent images
        original_mode = img.mode
        if format == 'WEBP' and original_mode in ('RGBA', 'LA'):
            img = img.convert('RGBA')
        elif format == 'JPEG':
            # JPEG doesn't support transparency
            if original_mode in ('RGBA', 'LA'):
                # Create white background
                background = Image.new('RGB', img.size, (255, 255, 255))
                if original_mode == 'RGBA':
                    background.paste(img, mask=img.split()[3])
                img = background
            else:
                img = img.convert('RGB')

        # Resize if needed
        if max(img.size) > max_size:
            img.thumbnail((max_size, max_size), Image.Resampling.LANCZOS)

        # Save with optimization
        save_kwargs = {'optimize': True}
        if format == 'WEBP':
            save_kwargs['quality'] = quality
            save_kwargs['method'] = 6  # Max compression effort
        elif format == 'JPEG':
            save_kwargs['quality'] = quality
        elif format == 'PNG':
            save_kwargs['compress_level'] = 9

        img.save(output_path, format=format, **save_kwargs)

    # Show file size reduction
    original_size = input_path.stat().st_size
    optimized_size = output_path.stat().st_size
    reduction = (1 - optimized_size / original_size) * 100

    print(f"✓ Optimized: {input_path.name}")
    print(f"  Original: {original_size:,} bytes")
    print(f"  Optimized: {optimized_size:,} bytes (-{reduction:.1f}%)")

    return str(output_path)


def get_image_dimensions(image_path: str) -> Tuple[int, int]:
    """Get image width and height."""
    with Image.open(image_path) as img:
        return img.size


def create_placeholder_image(
    width: int,
    height: int,
    output_path: str,
    color: Tuple[int, int, int] = (200, 200, 200),
) -> str:
    """
    Create a solid color placeholder image.
    Useful for dummy data during development.

    Args:
        width: Image width in pixels
        height: Image height in pixels
        output_path: Path to save image
        color: RGB color tuple (default: gray)

    Returns:
        Path to created image
    """
    output_path = Path(output_path)
    output_path.parent.mkdir(parents=True, exist_ok=True)

    img = Image.new('RGB', (width, height), color)
    img.save(output_path, format='PNG')

    print(f"✓ Created placeholder: {output_path}")
    return str(output_path)


def batch_optimize(
    input_dir: str,
    output_dir: str,
    pattern: str = "*.png",
    max_size: int = 2048,
    quality: int = 80,
) -> list[str]:
    """
    Optimize all images in a directory.

    Args:
        input_dir: Directory containing input images
        output_dir: Directory to save output images
        pattern: File pattern to match
        max_size: Maximum dimension
        quality: WebP quality

    Returns:
        List of output file paths
    """
    input_dir = Path(input_dir)
    output_dir = Path(output_dir)
    output_dir.mkdir(parents=True, exist_ok=True)

    input_files = list(input_dir.glob(pattern))
    if not input_files:
        print(f"No files matching {pattern} found in {input_dir}")
        return []

    output_paths = []
    total_original = 0
    total_optimized = 0

    for i, input_file in enumerate(input_files, 1):
        print(f"\nProcessing {i}/{len(input_files)}: {input_file.name}")
        output_file = output_dir / f"{input_file.stem}.webp"

        try:
            output_path = optimize_image(
                str(input_file),
                str(output_file),
                max_size=max_size,
                quality=quality,
            )
            output_paths.append(output_path)

            total_original += input_file.stat().st_size
            total_optimized += Path(output_path).stat().st_size
        except Exception as e:
            print(f"✗ Error processing {input_file.name}: {e}")

    if output_paths:
        reduction = (1 - total_optimized / total_original) * 100
        print(f"\n✓ Batch complete:")
        print(f"  Total original: {total_original:,} bytes")
        print(f"  Total optimized: {total_optimized:,} bytes")
        print(f"  Total reduction: {reduction:.1f}%")

    return output_paths


@click.command()
@click.option('--input', '-i', required=True, help='Input image or directory')
@click.option('--output', '-o', help='Output image or directory')
@click.option('--batch', is_flag=True, help='Process entire directory')
@click.option('--pattern', default='*.png', help='File pattern for batch mode')
@click.option('--max-size', default=2048, help='Maximum dimension in pixels')
@click.option('--quality', default=80, help='WebP quality (1-100)')
@click.option('--format', default='WEBP', type=click.Choice(['WEBP', 'PNG', 'JPEG']))
def main(input: str, output: Optional[str], batch: bool, pattern: str, max_size: int, quality: int, format: str):
    """Optimize images: resize, compress, convert to WebP."""
    try:
        if batch:
            if output is None:
                output = str(Path(input) / 'optimized')
            results = batch_optimize(input, output, pattern, max_size, quality)
            print(f"\n✓ Processed {len(results)} images")
        else:
            result = optimize_image(input, output, max_size, quality, format)
            print(f"\n✓ Saved to: {result}")
    except Exception as e:
        print(f"\n✗ Error: {e}")
        raise click.Abort()


if __name__ == '__main__':
    main()
