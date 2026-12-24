# Native fetch-display — Linux x86-64 GNU as

Native host-side implementation of the GFB2 protocol, with no C or
Python runtime and no libc. The statically linked ELF uses Linux x86-64
syscalls for serial configuration, poll, exact reads/writes and raw
files. The existing GIGA GNU-as firmware and Python reference are
unchanged.

## Build and test

    make
    make test

GNU binutils (as and ld) are sufficient to build. Tests use Python,
Pillow, the adjacent reference simulator and Linux pseudo-terminals.
ImageMagick is optional, used by fetch-image and its integration test.
This version targets native 480x800 or 800x480 tightly packed RGB565
GFB2 firmware. It rejects the legacy GFB1 protocol and other formats.
The native client has passed a full-frame GIGA hardware readback test
(see Verification below).

## Raw operations

    build/fetch-display info /dev/ttyACM0
    build/fetch-display get /dev/ttyACM0 screen.rgb565
    build/fetch-display get /dev/ttyACM0 region.rgb565 200 300 100 100
    build/fetch-display put /dev/ttyACM0 region.rgb565 300 400 100 100

Coordinates are in native framebuffer order. Omit coordinates for the
whole registered frame. Put requires exactly width*height*2 input bytes,
splits oversized requests into <=32768-byte row strips, checks FNV-1a
per block, and reads back the entire selected rectangle for exact pixel
comparison. Exit 0 success, 1 mismatch, 2 invalid input/protocol/I/O.
A full upload is not atomic; earlier strips remain committed if an
upload is interrupted. The program opens the serial device exclusively
at 115200 in raw mode (never 1200), bounds the supported geometry, and
times out after five seconds of inactivity. It does not expose RAM
addresses or write flash. It leaves the tty in raw 115200 mode.

Convert packed 8-bit RGB to and from little-endian RGB565 in assembly:

    build/fetch-display pack image.rgb image.rgb565
    build/fetch-display unpack image.rgb565 image.rgb

Raw conversion input sizes are bounded to one native display frame.
No PNG/JPEG/WebP decoder is embedded in the native executable.

## Fullscreen images

The optional shell adapter uses ImageMagick to decode, fit without
stretching, center on black, and apply clockwise rotation. The native
assembler executable performs RGB565 conversion, the actual transfers,
checksums and readback verification.

    ./fetch-image upload /dev/ttyACM0 wallpaper.webp
    ./fetch-image download /dev/ttyACM0 screenshot.png

Auto rotation maps landscape input into the GIGA's native 480x800
portrait buffer; override with an additional 0, 90, 180 or 270 argument.
The download remains in native framebuffer orientation. ImageMagick's
resampling can differ from Pillow's; the independent readback is checked
against the exact native upload bytes, not a particular resize library.

## Verification

The native executable assembles and links locally. Four integration
tests passed: both native orientations, raw region read/write and
full-frame tiled transfer against the Python reference over PTYs,
checksum corruption/bounds checks, RGB888/RGB565 conversion equivalence,
and ImageMagick adapter upload/download.

### Hardware verification — 2026-12-22 (Tux, owner-supplied)

The owner reports the native GNU-as client successfully ran on the real
Arduino GIGA R1 WiFi and Display Shield:

```text
PASS: 0/384000 different pixels
```

This establishes exact full-frame RGB565 readback for the reported
native-client upload (768000 bytes), using the existing GFB2 firmware.
No raw capture hashes were supplied. It does not establish hardware
coverage of every CLI operation, interrupted transfers, concurrent
renderers, or other pixel formats.


## Python vs native transfer benchmark

After building, run from the adjacent Python directory:

    cd ../python
    python3 benchmark_giga.py --port /dev/ttyACM0 --rounds 4 --output benchmark-giga.json

Each paired round uploads the same inverted RGB565 frame with both clients,
verifies the entire readback, and alternates execution order. Untimed
restoration before every trial means that each timed upload changes
the framebuffer; the original framebuffer is backed up as a raw file
and restored and verified at the end. The display will temporarily change.
Close any other serial client, and keep the GIGA running its static GFB2
firmware throughout. The result includes every sample and median useful
payload throughput (MiB/s) for uploads and downloads separately.

The native executable offers machine-readable per-phase monotonic timing:

    build/fetch-display bench-get /dev/ttyACM0 screen.rgb565
    build/fetch-display bench-put /dev/ttyACM0 screen.rgb565

The latter prints upload_ns and download_ns alongside its pixel comparison.
The former prints only download_ns. Timings exclude initial port
configuration and descriptor handshake, filesystem I/O, image conversion,
and final pixel comparison/printing. Protocol handshakes within an
operation, checksum computation, USB/firmware wait and the download's
readback transport are included; Python's per-strip handshakes are part
of its existing implementation. These are end-to-end transfer speeds,
not an isolated CPU instruction benchmark. Measured board speeds are recorded below.

### Hardware benchmark — 2026-12-22 (Tux, owner-supplied)

Median transfer time and useful data throughput, full RGB565 framebuffer:

| Direction | Python | GNU-as | Speedup |
| --- | ---: | ---: | ---: |
| Upload | 3.213 s (0.228 MiB/s) | 3.095 s (0.237 MiB/s) | 1.04x |
| Download | 1.285 s (0.570 MiB/s) | 1.179 s (0.621 MiB/s) | 1.09x |

These wall-clock results do not isolate host CPU, USB and device processing.
The new optional GFT1 profile in the M7 firmware provides nested elapsed
time counters for these phases. The benchmark results above predate that
instrumentation. The raw sample JSON was not supplied.

The subsequent GFT1 real-board profile confirmed zero pixel differences
and a local inversion of 15.843 ms on M7 (16.217 ms host elapsed), with
restoration verified. See the [firmware profile evidence](../../../../examples/fetch-display/README.md#gft1-device-profiling-and-local-inversion)
for the complete counters. The GFT1 values are separate profiled runs,
not replacements for the uninstrumented benchmark medians above.
