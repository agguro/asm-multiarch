#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
# Optional host-only tool: convert the 400x400 logo to RGB565 little-endian.
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
if command -v magick >/dev/null; then converter=magick
elif command -v convert >/dev/null; then converter=convert
else echo 'Install ImageMagick to regenerate the logo.' >&2; exit 1
fi
tmp=$(mktemp)
trap 'rm -f -- "$tmp"' EXIT
# Composite transparency against black, without changing geometry.
"$converter" logo.webp -background black -alpha remove -alpha off -colorspace sRGB -depth 8 rgb:- > "$tmp"
python3 - "$tmp" <<'PY'
from pathlib import Path
import struct
import sys
rgb = Path(sys.argv[1]).read_bytes()
assert len(rgb) == 400 * 400 * 3, "Expected 400 x 400 RGB image"
pixels = [(rgb[i] >> 3) << 11 | (rgb[i+1] >> 2) << 5 | (rgb[i+2] >> 3)
          for i in range(0, len(rgb), 3)]
Path("logo.rgb565").write_bytes(struct.pack("<" + "H" * len(pixels), *pixels))
print(f"logo.rgb565: {len(pixels)} RGB565 pixels ({2*len(pixels)} bytes)")
PY
