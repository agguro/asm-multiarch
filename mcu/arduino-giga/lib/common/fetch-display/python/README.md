# Generic fetch-display — Python reference implementation

This is the generic Python protocol reference and host client.
It is independent of the logo. The installed GFB1 firmware remains read-only:
regions are cropped on the host after downloading the whole framebuffer.
The GFB2 firmware in examples/fetch-display implements region reads and
staged RGB565 writes up to 32768 bytes. The owner verified a real-board
100 x 100 region copy with zero differing pixels across the entire frame. Python simulation supports all listed formats;
real GFB2 firmware currently supports only packed RGB565.

## Use

Dependencies: python3, python3-pil, python3-serial (serial access only).
Run from this directory:

    python3 -m unittest -v
    python3 fetch_display.py --port /dev/ttyACM0 --output screen.png
    python3 fetch_display.py --port /dev/ttyACM0 --region 50 100 100 100 --output region.png
    python3 fetch_display.py --simulate screen.png --region 50 100 100 100 --output simulated.png
    python3 fetch_display.py --simulate screen.png --upload image.png --x 25 --y 50 --output uploaded.png --save-frame updated.png

Upload dimensions come from the image. Upload automatically reads the
region back and compares exact packed pixels; the simulator only writes
its private bytearray, never the device. Use --expected reference.png for
independently generated expected pixels, --raw for tightly packed native
bytes, --report and --difference to override analysis output paths.
Exit 0 = success, 1 = comparison differs, 2 = invalid request or error.
A difference PNG is a grayscale mask (white = different pixel).

For simulated ARGB8888 use --format ARGB8888. Pixels are little-endian
BGRA bytes; alpha is retained, not composited. BGR888 is explicit byte
order, not an assertion about every LTDC configuration. RGB565 is
little-endian; formats without alpha composite against --background
(default #000000). Uploading transparent pixels replaces them with their
matte/alpha representation; it does not blend into the old framebuffer.
PNG comparisons use the same conversion. This checks registered layer
memory, not LCD output or composited LTDC layers.

## GFB2 wire format

All integers are unsigned little-endian. Coordinates are zero-based in
native framebuffer order, no rotation. Only one registered framebuffer
per connection is supported; 8 MiB maximum storage, dimensions <=8192,
pitch >= width * bytes-per-pixel. Padding is not transmitted with regions.

| Command | Host payload | Target response |
| --- | --- | --- |
| S | none | 24-byte descriptor |
| R | x,y,width,height (four u32) | status u8, then ready for N |
| N | none | next min(1024, remaining) packed pixel bytes + u32 FNV-1a |
| W | x,y,width,height (four u32) | status u8, then ready for data |
| upload data | min(1024, remaining) bytes + u32 FNV-1a | status u8 per block |

The S descriptor consists of magic GFB2, width, height, pitch*height,
format ID, pitch (four ASCII bytes and five u32). No RAM address travels
over the wire. GFB1 has the original 16-byte header; the client detects
it and never sends R or W to a legacy target.
Format IDs: 1 = RGB565_LE, 2 = BGR888, 3 = ARGB8888_LE (BGRA bytes).
Status: 0 success, 1 invalid request, 2 checksum error, 3 staging capacity exceeded. Region transfers
pack rows without padding and allow a short last block. FNV-1a uses
offset 0x811c9dc5 and prime 0x01000193, unsigned 32-bit wraparound.

The reference simulator snapshots a region at R and stages an entire
upload before committing its bytes on the final successful block. On
checksum error it discards the upload. A device implementation must match
this contract, including rejecting operations it cannot stage safely.
While receiving upload bytes, command letters have no special meaning.
For interrupted uploads, the real target must implement a timeout and
discard its staging buffer before accepting another S. The simulator is
in-process and can be recreated instead; it does not model elapsed time.

## Firmware follow-up (GNU-as)

- Register and validate a framebuffer descriptor, accessible shared SDRAM
  and reserved mailbox, without accepting arbitrary host addresses.
- Preserve the verified aligned M4 word-read path: extract byte lanes in
  registers for unaligned region boundaries, without out-of-range reads.
- For writes, preserve adjacent pixels and row padding; synchronize M7
  cache, M4, DMA2D and renderer before snapshot/commit. Never allow the
  host to write arbitrary RAM or flash.
- Reserve staging memory or reject uploads that exceed staging capacity.
- Implement status/timeout handling, then link and test on each core.
- Extend hardware validation beyond the verified static RGB565 region
  copy, including alpha/stride, concurrent writers and memory coherence.

The first real-board GFB2 relay reuses the unchanged 1024-byte M4 monitor;
its static renderer has no concurrent writer, and M7 gathers region bytes
from D2 SRAM and stages writes. The 32 KiB upload limit protects M7 RAM.
On timeout, allow at least five seconds for the target to abandon the
partial request before starting again.

Hardware test (modifies the target rectangle):

    python3 test_hardware_copy.py --port /dev/ttyACM0

Add --restore to restore and verify the original destination. The script
compares the entire resulting framebuffer against the expected copy, so
changes outside the requested rectangle also fail the test.

Hardware evidence (2026-12-22, Tux, owner-supplied):

    PASS: 0/384000 differing pixels

Default source (200, 300, 100, 100), destination (300, 400), 20000 bytes.
This verifies region read/write and unchanged surrounding pixels in that
static RGB565 test, not all simulator formats or maximum upload sizes.


## Fullscreen image upload

Use the current GFB2 firmware; no reflashing is needed:

    python3 fetch_display.py --port /dev/ttyACM0 --upload wallpaper.webp --fullscreen --output displayed.png

The image is fitted to the screen without stretching or cropping, centered
on an opaque matte (black by default; change with --background). Auto
rotation maps landscape images into the GIGA's native 480x800 portrait
buffer clockwise; portrait sources remain native. For a native 800x480
buffer auto rotation is zero. Override with --rotate 0/90/180/270
(clockwise), for example --rotate 0 for an already native-oriented image.

Uploads larger than 32768 bytes are automatically divided into packed
row strips, including positioned non-fullscreen uploads. Every strip is
a separate GFB2 transaction; a complete 480x800 RGB565 upload uses 24
transactions. It is not atomic across the whole screen: an interrupted
transfer may leave earlier strips visible. The client downloads the
entire selected rectangle afterward and compares packed pixel bytes,
writing the captured PNG, analysis JSON and difference PNG. The output
image and reference coordinates use native framebuffer orientation.
An explicit --expected image, if supplied, must already have the native
output dimensions.

Python fullscreen behavior and bounded strip uploads are covered by
simulator tests.

Hardware verification (2026-12-22, Tux, owner-supplied): a fullscreen
LMDE wallpaper upload to the real GIGA using the existing GFB2 firmware
reported:

    PASS: 0/384000 different pixels

This establishes exact full-frame RGB565 readback for that upload, using
bounded strip transactions without a firmware update. It does not
establish atomic fullscreen replacement, other physical pixel formats,
or concurrent rendering. No raw capture hashes were supplied.
