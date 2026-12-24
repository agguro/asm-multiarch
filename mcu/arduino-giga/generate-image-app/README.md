# generate-image-app

Generate an independent Arduino GIGA R1 / Display Shield image application
from a normal picture. Installation: place this directory at the root of
the existing asm-arduino-giga repository, next to lib/ and examples/.

The generator converts the source on the host once; it creates all source
and build files for the new Cortex-M7 firmware project. No converter, Python
or Pillow is copied into the generated project. The existing central
Arduino/Mbed display libraries and ARM toolchain are still needed.

## Install the generator dependency

```bash
cd generate-image-app
make setup
```

This installs python3-pil on Debian-based Linux. No root privileges are needed
for generation itself.

## Generate a project

From the repository's generate-image-app directory:

```bash
make create \
    PROJECT=../examples/agguro \
    IMAGE="$HOME/Pictures/agguro.png" \
    FORMAT=idx8 \
    ORIENTATION=landscape \
    CROP=1
```

PROJECT and IMAGE are required. The destination's parent directory must
already exist. The generator refuses to replace any existing file,
directory or symlink at PROJECT. It converts and validates in a staging
directory before installing the completed project.

| Variable | Default | Description |
|---|---|---|
| PROJECT | required | New project directory |
| IMAGE | required | PNG, WebP, JPEG or other Pillow-readable input |
| FORMAT | idx8 | idx8 (8-bit index + RGB565 palette) or rgb565 |
| CROP | 1 | Trim wholly black outer rows and columns; 0 keeps them |
| ORIENTATION | landscape | landscape (800 × 480) or portrait (480 × 800) |
| MAX_WIDTH | selected screen width | Maximum displayed width |
| MAX_HEIGHT | selected screen height | Maximum displayed height |
| GIGA_LIBDIR | ../lib | Shared Arduino/Mbed libs, relative to generator |
| PYTHON | python3 | Host Python interpreter |

Paths to the source and output may contain spaces. Ordinary GNU Make paths
to the central libraries relative to the project must not contain spaces
or other Make-special characters. The generator writes the correct relative
library path in the generated config.mk; override GIGA_LIBDIR when building
a moved project if necessary.

PNG transparency is composited against black. Cropping removes only fully
black exterior margins; neither non-black content nor the original source
is overwritten. The image is resized to fit the selected screen orientation (or smaller
specified limits), preserving aspect ratio. The physical framebuffer remains
RGB565. Orientation is selected at generation time, not with a run-time
rotation command. The renderer copies normally when native and selected
orientations agree, rotates clockwise for landscape content on a native
portrait framebuffer and counterclockwise in the inverse case.

For a portrait application:

```bash
make create PROJECT=../examples/portrait IMAGE=/path/photo.png ORIENTATION=portrait
```

MAX_WIDTH and MAX_HEIGHT are optional. If supplied, they must fit the
selected orientation.

## Generated project

```text
examples/agguro/
├── Makefile
├── config.mk
├── README.md
├── .gitignore
├── assets/
│   ├── source.png
│   └── image.bin
├── include/
│   ├── cortex.m7.inc
│   └── image.inc
├── scripts/
│   ├── check-image.sh
│   └── dfu.sh
└── src/
    └── m7.s
```

The retained original file extension depends on the source. Both image.bin
and image.inc are firmware inputs, not build outputs. Commit them along with
the source, Makefile, config and assembly. GNU as uses .include and .incbin
to embed the image. No runtime image decoding or extra framebuffer is needed.

## Build and run

```bash
cd ../examples/agguro
make check
make flash-run
```

The existing M7 library linker script is used; only the M7 application
partition is written and verified, not M4. The central DFU and ELF checks
are inherited from the earlier example. The M7 application has 786432
bytes of flash for both code and image. If the firmware is too large,
generate a new project with FORMAT=idx8 or smaller MAX_WIDTH/MAX_HEIGHT.

## Tests

```bash
make test
```

The test validates both asset formats in both orientations, pixel mapping, portrait defaults, invalid dimension rejection, output structure,
source preservation, refusal to overwrite, no incomplete project from an
invalid source and the M7-only flash-run command using a Make dry-run with
dummy library files. It does not use a physical GIGA or compile ARM
firmware. Build and verify on the configured development system before use.

Code is Apache 2.0, consistent with the earlier project.
