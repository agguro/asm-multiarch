# Christmas — indexed image rendering

Display the supplied Christmas photograph on the Arduino GIGA R1 WiFi
and GIGA Display Shield. Based on the tested logo example: M7 assembly,
the existing central Arduino/Mbed display libraries, direct writes to the
active RGB565 framebuffer and cache cleaning. No M4 firmware is flashed
or started by the default profile.

Place this directory at `examples/christmas/` in asm-arduino-giga. If not
already configured, run `./configure.sh` from the repository root.

```bash
make -C examples/christmas check
make -C examples/christmas flash-run
```

The existing DFU scripts verify the M7 application partition before leaving
DFU. The existing M4 flash partition is left unchanged.

## Image format

The original 1672 x 941 WebP is preserved in assets/christmas.webp.
It is fitted to 800 x 450 without cropping or noticeable aspect ratio
distortion. The 800 x 480 landscape screen shows a 15-pixel black border
above and below the picture. Native portrait framebuffers are handled
by rotating the image clockwise during the copy.

Instead of storing 720000 bytes of RGB565 directly in the 768 KiB M7
application partition, the program stores:

| File | Size | Description |
|---|---:|---|
| assets/image.idx8 | 360000 bytes | One palette index per pixel, row-major |
| assets/image.palette.rgb565 | 512 bytes | 256 little-endian RGB565 colours |
| include/image.inc | — | Generated width and height constants |

The colour palette is quantized offline with error diffusion; the image
therefore has fewer colours than the source. At runtime, each index is
expanded to RGB565 by a single table lookup and written to the framebuffer.
There is no image decoder, intermediate full-image buffer or image library
on the device. Both asset files are embedded by GNU as using .incbin.

The complete firmware (including the driver) must fit in the 786432-byte
partition; make check validates the final ELF and binary before flashing.

## Reuse with another image

The renderer is independent of the source image and its dimensions.
Regenerate the two assets and include using Python 3 and Pillow:

```bash
sudo apt install python3-pil
python3 examples/christmas/assets/generate-image.py /path/to/another-image.webp
make -C examples/christmas check-asset
make -C examples/christmas check
```

The converter accepts Pillow-supported formats and preserves aspect ratio.
Use --max-width and --max-height if a smaller bitmap is required to meet
the flash budget. The asset and dimensions are generated together; changing
them triggers reassembly. Keep the two binary assets and include in Git,
as they are firmware input rather than build outputs.

## Validation

make check-asset uses Python's standard library to check the asset sizes
and every source/destination pixel mapping for both native geometries.
The Makefile retains the previous DFU, partition and image-safety checks.

Host validation is not a hardware test: the full ARM compilation, actual
linked image size and the result on a physical GIGA remain to be verified.
Original code is provided under the repository's Apache 2.0 licence.
Ownership of the supplied photograph is unchanged.
