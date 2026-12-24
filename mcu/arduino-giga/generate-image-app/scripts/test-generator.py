#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Host tests for the standalone project generator."""
from pathlib import Path
import os
import subprocess
import sys
import tempfile
from PIL import Image

root = Path(__file__).resolve().parents[1]
def run(*args, success=True):
    # Each invocation models a fresh user shell rather than inheriting the
    # outer make test's exported configuration or command-line overrides.
    env = os.environ.copy()
    for key in ("PROJECT", "IMAGE", "FORMAT", "CROP", "ORIENTATION", "MAX_WIDTH",
                "MAX_HEIGHT", "GIGA_LIBDIR", "MAKEFLAGS", "MFLAGS", "MAKEOVERRIDES"):
        env.pop(key, None)
    result = subprocess.run(args, text=True, capture_output=True, env=env)
    if (result.returncode == 0) != success:
        raise AssertionError(f"Unexpected status: {args}\n{result.stdout}\n{result.stderr}")
    return result.stdout + result.stderr

with tempfile.TemporaryDirectory() as tmp:
    tmp = Path(tmp)
    libdir = tmp / "lib" / "m7"
    libdir.mkdir(parents=True)
    for name in ("linker_script.ld", "ldflags.txt", "link-objects.txt", "core.a", "libmbed.a"):
        (libdir / name).touch()  # dry-run fixtures, not a real runtime
    original = tmp / "source with spaces.png"
    img = Image.new("RGBA", (7, 5), (0, 0, 0, 0))
    for y in range(1, 3):
        for x in range(2, 5):
            img.putpixel((x, y), (255, 0, 0, 255))
    img.save(original)
    for orientation in ("landscape", "portrait"):
        for fmt, expected in (("idx8", 512 + 6), ("rgb565", 12)):
            project = tmp / ("project " + orientation + " " + fmt)
            command = ("make", "-C", str(root), "create", f"PROJECT={project}", f"IMAGE={original}",
                       f"GIGA_LIBDIR={libdir.parent}", f"FORMAT={fmt}", f"ORIENTATION={orientation}", "MAX_WIDTH=3", "MAX_HEIGHT=3")
            run(*command)
            binfile = project / "assets/image.bin"
            assert binfile.stat().st_size == expected
            if fmt == "rgb565":
                assert binfile.read_bytes() == bytes([0, 248]) * 6
            else:
                data = binfile.read_bytes()
                assert all(data[i*2:i*2+2] == bytes([0, 248]) for i in data[512:])
            assert (project / "assets/source.png").read_bytes() == original.read_bytes()
            assert "GIGA_LIBDIR ?= ../lib" in (project / "config.mk").read_text()
            assert not list(project.rglob("*.py"))
            assert not (project / "build").exists()
            first = binfile.read_bytes()
            run(*command, success=False)
            assert binfile.read_bytes() == first
            output = run("make", "-C", str(project), "-n", "flash-run")
            assert "write-m7" in output and "write-m4" not in output and "write-both" not in output
            assert "RESET_AFTER_FLASH=\"1\"" in output
            assert "python" not in output and "generate-image" not in output
            print(f"{orientation}/{fmt}: content, source, layout, no overwrite and M7-only dry-run OK")
    tall = tmp / "tall.png"
    Image.new("RGB", (3, 5), (0, 255, 0)).save(tall)
    full = tmp / "full portrait"
    run("make", "-C", str(root), "create", f"PROJECT={full}", f"IMAGE={tall}",
        f"GIGA_LIBDIR={libdir.parent}", "ORIENTATION=portrait")
    assert (full / "assets/image.bin").stat().st_size == 480*800+512
    metadata = (full / "include/image.inc").read_text()
    assert ".equ IMAGE_VIEW_WIDTH,  480" in metadata
    assert ".equ IMAGE_VIEW_HEIGHT, 800" in metadata
    assert ".equ IMAGE_WIDTH,  480" in metadata and ".equ IMAGE_HEIGHT, 800" in metadata
    invalid = tmp / "invalid portrait dimensions"
    run("make", "-C", str(root), "create", f"PROJECT={invalid}", f"IMAGE={tall}",
        "ORIENTATION=portrait", "MAX_WIDTH=800", success=False)
    assert not invalid.exists()
    print("Portrait defaults: 480x800 and invalid dimensions rejected")
    broken = tmp / "bad.webp"
    broken.write_bytes(b"not an image")
    failed = tmp / "failed"
    run("make", "-C", str(root), "create", f"PROJECT={failed}", f"IMAGE={broken}", success=False)
    assert not failed.exists()
    assert not list(tmp.glob(".generate-image-*"))
    print("Invalid image: no partial project left behind")
print("All generator tests passed (real ARM compilation not exercised).")
