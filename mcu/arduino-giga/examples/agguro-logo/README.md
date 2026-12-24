# Centred logo — direct RGB565 rendering

Display the supplied 400 x 400 logo on the Arduino GIGA Display Shield.
The M7 initializes the Arduino_H7_Video driver using the existing central
Mbed library set, clears the active framebuffer and copies the original
logo pixels into its centre. No M4 program is started or flashed by the
default logo profile.

Place this directory at `examples/logo/` in asm-arduino-giga. If not
already configured, run `./configure.sh` from the repository root.

```bash
make -C examples/logo check
make -C examples/logo flash-run
```

The default TEST is m7. The existing DFU targets write and verify only
the M7 application partition, then leave DFU. The previous M4 flash
partition is left unchanged.

## Image

- Original asset: `assets/logo.webp` (400 x 400, supplied by the owner).
- Embedded image: `assets/logo.rgb565` (160000 little-endian 16-bit pixels).
- Transparency is composited against black. The original source is unchanged.
- The image is not rescaled. Native portrait coordinates are rotated
  clockwise during rendering for landscape viewing; on an already native
  landscape framebuffer the pixels are copied without rotation.
- The 320000-byte RGB565 asset is embedded directly into flash by GNU as
  using .incbin. No image library is used at runtime.

The generated .rgb565 asset is input data, not a firmware binary, and
must be tracked together with the original WebP if this example is committed.
Only the application's original code is provided under the repository's
Apache 2.0 license; ownership of the supplied logo is unchanged.

Optional: regenerate the asset with ImageMagick and Python 3 on the host:

```bash
bash examples/logo/assets/generate-logo.sh
```

The asset size and pixel mapping for both native geometries have been
validated, and GNU make dry-run confirms the M7-only flash target.
The actual ARM compilation, image checks and display output must still
be tested on the GIGA.
