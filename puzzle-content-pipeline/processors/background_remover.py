"""
Background Removal Processor
Uses rembg for automatic background removal of characters and items.
Agent A: Content Pipeline
"""

import os
from pathlib import Path
from typing import Optional
from PIL import Image
import click

try:
    from rembg import remove
except ImportError:
    remove = None
    print("Warning: rembg not installed. Install with: pip install rembg")


def remove_background(
    input_path: str,
    output_path: Optional[str] = None,
    alpha_matting: bool = False,
    alpha_matting_foreground_threshold: int = 240,
    alpha_matting_background_threshold: int = 10,
) -> str:
    """
    Remove background from an image.

    Args:
        input_path: Path to input image
        output_path: Path to save output (auto-generated if None)
        alpha_matting: Enable alpha matting for better edges
        alpha_matting_foreground_threshold: Foreground threshold (0-255)
        alpha_matting_background_threshold: Background threshold (0-255)

    Returns:
        Path to output image

    Raises:
        FileNotFoundError: If input file doesn't exist
        ImportError: If rembg is not installed
    """
    if remove is None:
        raise ImportError("rembg is not installed. Install with: pip install rembg")

    input_path = Path(input_path)
    if not input_path.exists():
        raise FileNotFoundError(f"Input file not found: {input_path}")

    # Auto-generate output path if not provided
    if output_path is None:
        output_path = input_path.parent / f"{input_path.stem}_nobg{input_path.suffix}"
    else:
        output_path = Path(output_path)

    # Ensure output directory exists
    output_path.parent.mkdir(parents=True, exist_ok=True)

    # Load image
    with Image.open(input_path) as img:
        # Convert to RGBA if not already
        if img.mode != 'RGBA':
            img = img.convert('RGBA')

        # Remove background
        output = remove(
            img,
            alpha_matting=alpha_matting,
            alpha_matting_foreground_threshold=alpha_matting_foreground_threshold,
            alpha_matting_background_threshold=alpha_matting_background_threshold,
        )

        # Save output
        output.save(output_path, format='PNG')

    print(f"✓ Background removed: {output_path}")
    return str(output_path)


def batch_remove_background(
    input_dir: str,
    output_dir: str,
    pattern: str = "*.png",
    alpha_matting: bool = False,
) -> list[str]:
    """
    Remove background from all images in a directory.

    Args:
        input_dir: Directory containing input images
        output_dir: Directory to save output images
        pattern: File pattern to match (default: *.png)
        alpha_matting: Enable alpha matting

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
    for i, input_file in enumerate(input_files, 1):
        print(f"Processing {i}/{len(input_files)}: {input_file.name}")
        output_file = output_dir / f"{input_file.stem}_nobg.png"

        try:
            output_path = remove_background(
                str(input_file),
                str(output_file),
                alpha_matting=alpha_matting,
            )
            output_paths.append(output_path)
        except Exception as e:
            print(f"✗ Error processing {input_file.name}: {e}")

    return output_paths


@click.command()
@click.option('--input', '-i', required=True, help='Input image or directory')
@click.option('--output', '-o', help='Output image or directory')
@click.option('--batch', is_flag=True, help='Process entire directory')
@click.option('--pattern', default='*.png', help='File pattern for batch mode')
@click.option('--alpha-matting', is_flag=True, help='Enable alpha matting')
def main(input: str, output: Optional[str], batch: bool, pattern: str, alpha_matting: bool):
    """Remove background from images using rembg."""
    try:
        if batch:
            if output is None:
                output = str(Path(input) / 'output')
            results = batch_remove_background(input, output, pattern, alpha_matting)
            print(f"\n✓ Processed {len(results)} images")
        else:
            result = remove_background(input, output, alpha_matting)
            print(f"\n✓ Saved to: {result}")
    except Exception as e:
        print(f"\n✗ Error: {e}")
        raise click.Abort()


if __name__ == '__main__':
    main()
