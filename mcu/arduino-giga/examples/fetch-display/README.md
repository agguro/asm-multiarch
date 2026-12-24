# Fetch display — dual-core RGB565 framebuffer capture

A standalone Arduino GIGA R1 WiFi and Display Shield example: M7 renders
the supplied 400 x 400 logo; M4 reads the framebuffer and M7 relays it to
the laptop over USB CDC. The original `examples/agguro-logo` remains a
separate M7 display example.

The default profile is `TEST=capture` with `CAPTURE_READ=32` and
`CAPTURE_PROTOCOL=2` (GFB2). GFB2 has passed the real-board RGB565 region-copy test below; use
`CAPTURE_PROTOCOL=1` for the legacy read-only firmware. Configure the
repository with `./configure.sh` if necessary. `TEST=m7` is an optional
M7-only rendering profile; it does not install a capture monitor.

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
bash examples/fetch-display/assets/generate-logo.sh
```

RGB565 has no alpha channel. Transparent source pixels are composited
against black by the asset generator; the M7 clears the framebuffer to
RGB565 0x0000. Black here is an explicit background, not transparency or
a guaranteed reset value. For other backgrounds, the expected reference
must use the same compositing as the renderer. Future ARGB or multilayer
capture must account for alpha, layer ordering and background colour;
that is not implemented by this single-layer RGB565 example.

## GFB2 — region capture and bounded upload (default)

GFB2 uses the existing M4 aligned-block reader unchanged; M7 gathers
packed regions from verified mailbox blocks and returns only the selected
pixels over USB. M7 also accepts RGB565 uploads up to 32768 bytes (16384
pixels). All packets are staged and verified before any framebuffer store;
M7 cleans the framebuffer cache before acknowledging the final block.
An oversized upload returns status 3, with no framebuffer writes.
The static logo renderer remains the sole other writer; dynamic rendering,
other cores writing the frame, alpha and multiple LTDC layers are not yet
supported by this firmware. The panel may scan out during commit.

Build using `make CAPTURE_PROTOCOL=2 check`. The M4 image is unchanged,
so if the existing 32-bit capture monitor is still installed, back up and
flash M7 only using `make CAPTURE_PROTOCOL=2 flash-m7-run`. Otherwise
install both images with `make CAPTURE_PROTOCOL=2 flash-run`.
The old scripts/capture.py expects GFB1; from examples/fetch-display use
the generic client instead:

```bash
cd ../../lib/common/fetch-display/python
python3 fetch_display.py --port /dev/ttyACM0 --region 200 300 100 100 --output region.png
python3 fetch_display.py --port /dev/ttyACM0 --upload region.png --x 300 --y 400 --output uploaded.png
```

Run `python3 test_hardware_copy.py --port /dev/ttyACM0` for full-frame
before/after verification, including unchanged pixels outside the target.
It deliberately modifies the live display; `--restore` requests restoration.
### Hardware verification — 2026-12-22 (Tux, owner-supplied)

The owner ran `python3 test_hardware_copy.py --port /dev/ttyACM0` on the
Arduino GIGA R1 WiFi with the Display Shield and reported:

```text
PASS: 0/384000 differing pixels
```

The default test reads the 100 x 100 region at (200, 300), uploads its
20000 RGB565 bytes at (300, 400), and compares all 384000 pixels against
the expected result. The owner also supplied a photograph showing the
copied square on the physical LCD. This verifies the static region-copy
path and preservation of pixels outside the destination for this run.
It does not establish arbitrary upload sizes, concurrent renderers,
restoration, other pixel formats, or multilayer compositing. No raw
capture/report hashes were supplied for this run.

## Dual-core USB framebuffer capture (legacy GFB1)

The following historical instructions apply to `CAPTURE_PROTOCOL=1`.
Set it explicitly when building or flashing, or export it in the shell.
The original GFB1 hardware results below do not verify GFB2.

The legacy capture profile
uses the existing logo renderer on M7 and starts a bare-metal M4 monitor
after M7 has cleaned the framebuffer cache. M4 copies actual SDRAM bytes
into the reserved D2 mailbox and calculates FNV-1a for every 1024-byte block.
M7 owns the existing Arduino USB CDC endpoint and relays the blocks.

No SWD probe or new cable is required. The initial installation does flash
both application partitions. Subsequent captures neither reset nor flash
the GIGA. Back up the current firmware first.

From the repository root:

```bash
make -C examples/fetch-display TEST=capture CAPTURE_PROTOCOL=1 check
make -C examples/fetch-display TEST=capture CAPTURE_PROTOCOL=1 download
make -C examples/fetch-display TEST=capture CAPTURE_PROTOCOL=1 flash-run
```

As a normal user on the laptop, with pyserial and Pillow installed (on
Debian: python3-serial and python3-pil), close any serial monitor and run:

```bash
cd examples/fetch-display
python3 scripts/capture.py --port /dev/ttyACM0 \
    --output screenshot.png --raw screenshot.rgb565
```

Choose the actual serial device, preferably its /dev/serial/by-id path.
The host saves the native geometry and compares every RGB565 pixel with
the embedded logo asset and black background, including the original
clockwise portrait rotation. Exit 0 = identical; 1 = pixel mismatch;
2 = capture/IO error. Use --no-compare for capture only. No ordinary
commands accept arbitrary RAM addresses.

Host-only tests:

```bash
python3 examples/fetch-display/scripts/test_capture.py
```

Protocol: S returns a 16-byte little-endian header (GFB1, width, height,
byte count). N returns the next 1024 raw bytes and its 32-bit little-endian
FNV-1a checksum computed on M4. Each request is acknowledged using a
distinct mailbox sequence. On timeout, start a new S session; if the
USB stream was interrupted, close and reopen the port and let pending
data drain. A device stuck in the underlying USB driver may need recovery.

The final 16 KiB of D2 SRAM is reserved as in hello-world-shared. The
first 0x500 bytes are the cache-line-separated mailbox and data area;
M4's RAM starts at 0x30044500. The M7 ELF overlap check rejects allocated
sections in this region, but the installed M7 linker script and any
dynamic allocations must also respect this reservation. No hardware
or option-byte changes are performed by the capture logic itself.

Scope: this is a static, tightly packed, single RGB565 logo framebuffer,
not a general LTDC multilayer screenshot service. It verifies the
framebuffer visible to M4, not the physical LCD or panel transport.
It requires a cooperating M7 relay; arbitrary M7 firmware cannot yet be
captured via USB. Do not write to the framebuffer during capture.

References: existing hello-world-shared boot and D2 reservation;
ArduinoCore-mbed 4.6.0 cores/arduino/main.cpp initializes _SerialUSB,
and USB/PluggableUSBSerial.h defines its available/read/write methods.
The capture profile calls those GNU ARM C++ ABI symbols directly, without
a new C++ sketch. See the owner-supplied hardware evidence below.

Initial development verification included six host tests, Python and Bash
syntax checks and Makefile dry-runs with placeholder libraries. Subsequent
hardware verification on Tux is documented below.

### Automated mismatch diagnostics

Every comparison now writes three additional files beside the requested
output PNG: `<stem>.expected.png`, `<stem>.difference.png` (red =
different RGB565 pixel), and `<stem>.analysis.json`. The report records
exact pixel and changed-byte counts, SHA256 hashes, bounds, low/high-byte
categories, x/y modulo 4 and byte offset modulo 8/32/64 histograms, XOR
frequencies, nearby whole-pixel and byte matches, and the first twenty
differences. Neighbor matches are observations, not proof of aliasing.
The strict comparison and its exit codes remain unchanged.

Analyze a saved capture again without connecting to or flashing a board:

```bash
python3 scripts/capture.py --input-raw screenshot.rgb565 \
    --width 480 --height 800 --output diagnostic.png
```

The raw input is never overwritten. Use `--report`, `--expected` or
`--difference` to choose output paths. The original host commands remain
compatible.

Hardware evidence supplied by the owner: two independently captured frames
of 768000 bytes had identical SHA256
2e92fc963014535736271f09408188ac7e30dffae8d887d529387c99c4489d5b.
Both yielded 6278 differing pixels out of 384000. The first twenty
reported differences had x mod 4 = 3 and identical low bytes. The cause of the byte-read failure remains unverified. See the successful
halfword and word results below.

### SDRAM read-width experiment

The capture monitor offers three build-time variants with identical
USB protocol, framebuffer geometry, M7 renderer, mailbox byte stores
and FNV-1a checksum ordering. Only M4's SDRAM read width and the
necessary register extraction/countdown differ:

| CAPTURE_READ | Source load | Bytes per iteration |
| --- | --- | ---: |
| 8 (diagnostic) | LDRB | 1 |
| 16 | LDRH | 2 |
| 32 (default) | LDR | 4 |

The existing 4-byte alignment check, 1024-byte block alignment and
block size guarantee appropriate alignment for all modes. Builds use
separate directories build/capture-8, -16 and -32. To compare with the
already running M7 capture firmware, build/check all three variants
first and then flash **only M4** for each experiment. The flash-run
operation resets/restarts the device, so the existing M7 renders the
logo again; it does not overwrite the M7 flash partition.

From examples/fetch-display:

```bash
for bits in 8 16 32; do
    make TEST=capture CAPTURE_PROTOCOL=1 CAPTURE_READ="$bits" check || break
    make TEST=capture CAPTURE_PROTOCOL=1 CAPTURE_READ="$bits" disasm-m4 || break
done
```

With the same reference asset and M7 capture firmware, preserve the
previous 8-bit capture and flash/capture each new variant:

```bash
make TEST=capture CAPTURE_PROTOCOL=1 CAPTURE_READ=16 flash-m4-run
python3 scripts/capture.py --port /dev/ttyACM0 \
    --output capture-16.png --raw capture-16.rgb565

make TEST=capture CAPTURE_PROTOCOL=1 CAPTURE_READ=32 flash-m4-run
python3 scripts/capture.py --port /dev/ttyACM0 \
    --output capture-32.png --raw capture-32.rgb565
```

Select the appropriate device port and enter DFU with the board's
normal procedure as needed. Back up the current firmware first.
A comparison exit 1 denotes mismatched pixels, not a transfer error.
Compare the generated JSON reports and hashes; do not relax exact
pixel comparison. A matching hash across read widths suggests the
read-width change does not explain the mismatch; a different hash
motivates further isolation. It does not alone identify the root cause.

Initial development verification used recipe dry-runs and a
register-extraction software model; subsequent hardware evidence follows.

### Hardware result — 2026-12-22 (Tux, owner-supplied)

For the same 480x800 static RGB565 reference (384000 pixels, 768000
bytes), the owner reports the following from the real Arduino GIGA R1
WiFi and Display Shield:

| M4 SDRAM read width | Different pixels | SHA256 |
| --- | ---: | --- |
| 8 / LDRB | 6278 (1.6349%) | 2e92fc963014535736271f09408188ac7e30dffae8d887d529387c99c4489d5b |
| 16 / LDRH | 0 (0.0000%) | bdf838cbac6e35f13ee9dec9decb4f7228cfb353d815a071f20d6f5dad13c4ef |
| 32 / LDR | 0 (0.0000%) | bdf838cbac6e35f13ee9dec9decb4f7228cfb353d815a071f20d6f5dad13c4ef |

HARDWARE_VERIFIED for this static framebuffer and aligned halfword/word
capture. LDRB is reproducibly incorrect on this test. The first twenty
recorded differing pixels had x modulo 4 = 3 and only the high byte
changed. The full alignment histogram has not been supplied.
The equal 16/32-bit hashes and zero pixel differences establish exact
agreement on this test, not the physical LCD output or arbitrary FMC
transactions. Source read width and extraction loop timing differ;
the specific hardware mechanism and silicon revision remain unknown.

The production capture profile now defaults to 32-bit aligned LDR
(CAPTURE_READ=32). Both narrower variants remain available for research.
No change to the M7 renderer, wire protocol or strict comparator.

Related primary source: STMicroelectronics ES0445 Rev 6, pp. 50–51
(revision history). Rev 5 dated 2024-09-17 listed incorrect CM4
subword data reads through FMC; Rev 6 dated 2025-09-01 removed that
entry. This historical note is relevant, not a confirmed match to
the observed failure. The ST documentation page also lists a newer
Rev 7; its detailed applicability has not been verified here.
See https://www.st.com/resource/en/errata_sheet/dm00530531-stm32h745-747xi-g-and-stm32h755-757xi-device-limitations-stmicroelectronics.pdf
and https://www.st.com/en/microcontrollers-microprocessors/stm32h747-757/documentation.html .

## GFT1 device profiling and local inversion

The GFB2 M7 relay supports three optional single-byte commands after S:

| Command | Response | Purpose |
| --- | --- | --- |
| Z | status u8 | Clear and enable timing counters |
| T | 60 bytes | Snapshot and disable timing: GFT1 followed by seven pairs of little-endian u32 microseconds/call counts |
| I | status u8 | Invert all registered RGB565 pixels locally; clean D-cache before acknowledgement |

Counter order: USB receive, USB transmit, M4 mailbox roundtrip, region
packing, FNV-1a, staged SDRAM commit, local inversion. Timing uses the
Arduino micros() API on M7. Durations overlap: packing includes mailbox
and hash, mailbox includes verification hash. USB receive includes host
waiting and USB processing; USB transmit measures time inside the USB
write API, not time on the physical wire. Mailbox time includes M4 work,
M7 request/response, cache and verification; it is not pure M4 CPU time.
The counters measure elapsed time, not CPU utilization, and profiling
adds measurement overhead. Inactive wrappers tail-branch to the original
operations. The M4 image is unchanged. Totals are bounded to 32-bit
microseconds; reset for every measured phase. Firmware is otherwise
compatible with existing GFB2 commands; an older firmware ignores these
new commands, so flash the new M7 image before profiling.

From lib/common/fetch-display/python:

```bash
python3 profile_giga.py --port /dev/ttyACM0 --output profile-giga.json
```

This backs up the existing framebuffer, profiles a host upload of inverted
pixels, profiles the verified readback, locally inverts the framebuffer
back, and verifies restoration. Use --invert-only and a fresh output
filename for a local inversion without transferring framebuffer bytes;
that operation leaves the screen inverted intentionally. Only the static
registered RGB565 framebuffer is supported; no arbitrary memory address
or flash write is exposed. Python protocol/model tests pass; the owner
also built, flashed and verified the M7 image and exercised the profile
on the physical GIGA (see below).

### Hardware verification — 2026-12-22 (Tux, owner-supplied)

The M7 image (467708 bytes) passed its flash readback and allocated-section
checks; existing M4 firmware was unchanged. The owner reported this
full-frame profile and exact readback on the real GIGA:

| Phase | Upload ms (calls) | Download ms (calls) |
| --- | ---: | ---: |
| Host elapsed | 3434.438 | 1457.423 |
| USB receive | 3371.763 (777) | 0.056 (1) |
| USB transmit | 6.269 (801) | 1030.942 (752) |
| Mailbox | — | 136.497 (750) |
| Pack | — | 141.479 (750) |
| Hash | 7.207 (753) | 14.966 (1500) |
| Commit | 21.941 (24) | — |

```text
PASS: 0/384000 different pixels
Original framebuffer restored and verified.
```

Local inversion (including framebuffer cache clean) took 15.843 ms on M7
and 16.217 ms host elapsed, with 0.008 ms USB transmit (one call).
A separate invert-only run reported 15.840 ms on M7, 16.761 ms host
elapsed and 0.008 ms USB transmit. That latter run intentionally left the
screen inverted. The verified inversion restores all 384000 original
pixels in the full profile test. The supplied output does not include raw
profile JSON or hashes; the values are owner-reported single runs.

USB receive elapsed time was about 98.2% of the upload host elapsed time;
USB write-call elapsed time was about 70.7% of download host elapsed time.
Local inversion's end-to-end command took about 212 times less time than
that profiled upload alone (3434.438 / 16.217). These are elapsed-time
observations, not isolated physical USB throughput or CPU utilization;
mailbox/hash/pack counters overlap and must not be summed. The result
supports keeping pixel operations on the GIGA when feasible.
