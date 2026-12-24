# Image template — Arduino GIGA R1 / Display Shield

Reusable M7 assembly application based on the logo and Christmas examples.
It displays one supplied image in the centre of the LCD, using the existing
central Arduino/Mbed display libraries. The CPU writes the active RGB565
framebuffer directly; no image decoder runs on the GIGA.

Place this directory at `examples/image/` in asm-arduino-giga. Run the
repository's existing `./configure.sh` if not already configured.

## Quick start

The included `image.png` is the supplied Agguro logo without the .net suffix.
Replace it, or select another source using IMAGE.

```bash
sudo apt install python3-pil
make -C examples/image check-asset
make -C examples/image check
make -C examples/image flash-run
```

To select a different image, including a path with spaces:

```bash
make -C examples/image IMAGE="/path/My photo.webp" flash-run
```

The same options must be passed to each separate build invocation; the default
source remains image.png. The default flash action writes and verifies only
the M7 application partition, then exits DFU. It does not flash M4.

## Host preparation

`make image` only converts source data and does not require the ARM toolchain.
`make check-asset` also verifies the asset size, format, digest and every
pixel mapping for native portrait and landscape framebuffers.

```bash
make image                               # compact mode, automatic crop
make image FORMAT=rgb565                  # direct RGB565
make image CROP=0                        # preserve original black margins
make image MAX_WIDTH=640 MAX_HEIGHT=360    # lower flash usage
```

Run these commands from this example directory. PNG, WebP, JPEG and other
Pillow-supported image formats are accepted; for animated sources the first
frame is used. EXIF orientation is respected. Transparency is composited on
black, and automatic cropping removes only completely black outer rows and
columns. An entirely black image is retained. The source is not edited.
The remaining content is resized (including upscaling if needed) to fit the
specified maximum dimensions in landscape without stretching or clipping.
Pixel dimensions are rounded to the nearest integer.

| Option | Default | Description |
|---|---|---|
| IMAGE | image.png | Input image |
| FORMAT | idx8 | idx8 or rgb565 |
| CROP | 1 | Trim black margins; 0 disables cropping |
| MAX_WIDTH | 800 | Maximum image width, 1–800 |
| MAX_HEIGHT | 480 | Maximum image height, 1–480 |
| PYTHON | python3 | Host Python interpreter |

## Generated data

All generated files go in build/m7/image/:

- image.inc: generated dimensions, bytes per pixel and palette length.
- image.bin: little-endian data in row-major order. In idx8 mode, the
  first 512 bytes are a 256-entry RGB565 palette followed by one index per
  pixel. In rgb565 mode, the file has two bytes per pixel and no palette.
- stamp: SHA-256 of the generated include and data. Its timestamp changes
  only when the embedded data or dimensions change.

GNU as includes the metadata with .include and binary bytes with .incbin.
Changing the source or options automatically refreshes the generated data.
The source is checked on every requested build. The ARM object is rebuilt
when the generated content changes. Generated files are excluded from Git.

The M7 clears the full screen, centres the converted raster, rotates its
pixel mapping clockwise when the native framebuffer is 480 x 800, then
cleans modified cache lines for display scanout. There is no second image
buffer in RAM and there is no runtime PNG/JPEG/WebP decoder.

## Flash budget

The M7 application partition is 768 KiB (786432 bytes) including the
Arduino/Mbed runtime. A full-screen 800 x 480 RGB565 image alone is 768000
bytes, normally too large once runtime code is included. Indexed mode
requires 384512 bytes for a full-screen asset. Use smaller maximum
dimensions if the actual linked firmware does not fit.

The original flash-address and size checks from the logo example remain
in place and run before the DFU write. Host tests do not guarantee that
the firmware builds or displays correctly on physical hardware.

The original code is provided under the repository's Apache 2.0 licence.
Ownership of the supplied logo is unchanged.
