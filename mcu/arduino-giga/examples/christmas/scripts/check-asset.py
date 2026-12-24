#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Host-side validation of bitmap and of the renderer's indexing equations."""
from pathlib import Path
import re
import struct

root = Path(__file__).resolve().parents[1]
inc = (root / "include/image.inc").read_text()
w = int(re.search(r"IMAGE_WIDTH,\s*(\d+)", inc).group(1))
h = int(re.search(r"IMAGE_HEIGHT,\s*(\d+)", inc).group(1))
assert 1 <= w <= 800 and 1 <= h <= 480
pixels = (root / "assets/image.idx8").read_bytes()
palette = struct.unpack("<256H", (root / "assets/image.palette.rgb565").read_bytes())
assert len(pixels) == w * h
for fw, fh in ((800, 480), (480, 800)):
    rotated = fw == 480
    dw, dh = (h, w) if rotated else (w, h)
    x0, y0 = (fw - dw) // 2, (fh - dh) // 2
    src = (h - 1) * w if rotated else 0
    pixel_step = -w if rotated else 1
    row_step = 1 if rotated else w
    visited = bytearray(w * h)
    frame = [0] * (fw * fh)
    for y in range(dh):
        p = src
        for x in range(dw):
            expected = (h - 1 - x) * w + y if rotated else y * w + x
            assert p == expected and 0 <= p < len(pixels)
            assert not visited[p]
            visited[p] = 1
            q = (y0 + y) * fw + x0 + x
            assert 0 <= q < len(frame)
            frame[q] = palette[pixels[p]]
            p += pixel_step
        src += row_step
    assert all(visited)
    print(f"{fw}x{fh}: image {dw}x{dh}, offset ({x0},{y0}), {sum(visited)} pixels verified")
print(f"Asset: {len(pixels) + 512} bytes; 256 RGB565 palette entries; OK")
