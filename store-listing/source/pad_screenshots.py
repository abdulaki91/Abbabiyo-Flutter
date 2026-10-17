"""Turns phone screenshots into 1080x1920 (9:16) store screenshots.

Raw captures from tall phones (720x1560, 1080x2400) break Google Play's
rule that the long side is at most twice the short side. This scales each
screenshot to 1920 px tall and widens it to 1080 px by continuing each
row's own edge color, so the added strips blend into the app background
instead of showing as bars. Output is 24-bit PNG (no alpha).

    python pad_screenshots.py <output-dir> <screenshot.png> [...]

Needs Pillow and numpy.
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image

W, H = 1080, 1920
MEDIAN_ROWS = 41  # removes streaks from text that touches the edge


def edge_colors(column: np.ndarray) -> np.ndarray:
    pad = MEDIAN_ROWS // 2
    padded = np.pad(column, ((pad, pad), (0, 0)), mode="edge")
    windows = np.lib.stride_tricks.sliding_window_view(padded, MEDIAN_ROWS, axis=0)
    return np.median(windows, axis=-1)


def pad(src: Path, dst: Path) -> None:
    img = Image.open(src).convert("RGB")
    width = round(img.width * H / img.height)
    if width > W:
        raise SystemExit(f"{src.name}: wider than 9:16, crop it instead")
    scaled = np.asarray(img.resize((width, H), Image.LANCZOS)).astype(np.float64)

    left = (W - width) // 2
    right = W - width - left
    out = np.empty((H, W, 3))
    out[:, left:left + width] = scaled
    out[:, :left] = edge_colors(scaled[:, :2].mean(axis=1))[:, None, :]
    out[:, left + width:] = edge_colors(scaled[:, -2:].mean(axis=1))[:, None, :]
    Image.fromarray(np.clip(out.round(), 0, 255).astype(np.uint8), "RGB").save(dst, optimize=True)


if __name__ == "__main__":
    out_dir = Path(sys.argv[1])
    out_dir.mkdir(parents=True, exist_ok=True)
    for arg in sys.argv[2:]:
        src = Path(arg)
        pad(src, out_dir / src.name)
        print(f"{src.name} -> {out_dir / src.name}")
