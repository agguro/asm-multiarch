# asm-arduino-giga

GNU assembler development environment for the **Arduino GIGA R1 WiFi**
(STM32H747), with separate Cortex-M7 and Cortex-M4 firmware images, a
bare-metal dual-core template, and graphics examples for the GIGA Display
Shield.

The application sources use GNU as. The optional Arduino/Mbed runtime and
display libraries are compiled separately, locally, and linked with the
assembly applications. No Arduino sketch is required to build the examples
once those libraries have been imported.

## Repository layout

```text
asm-arduino-giga/
|-- configure.sh              # Install, generate and import dependencies
|-- template/                  # Generic dual-core bare-metal project
|-- examples/
|   |-- hello-world/           # M7 and M4 display tests
|   |-- hello-world-shared/    # One shared RGB565 framebuffer
|   |-- hello-world-layers/    # Separate RGB565 framebuffers and LTDC layers
|   |-- agguro-logo/           # Direct RGB565 rendering of a centred image
|   `-- fetch-display/         # Dual-core RGB565 capture and pixel comparison
|-- lib/
|   |-- common/                # Reserved for reusable routines
|   |-- m4/                    # Locally imported M4 libraries
|   `-- m7/                    # Locally imported M7 libraries
|-- catalog/                   # Generated locally; not tracked
|-- README-central-libraries.md
`-- LICENSE
```

Each example contains its own Makefile, configuration, assembler sources,
includes, linker scripts, and DFU utilities. The imported external
libraries are shared at repository level, but M7 and M4 library sets are
kept strictly separate.

## Requirements

- Linux (developed on Debian/LMDE).
- Git, Bash, GNU make, GNU core utilities and util-linux (`flock`).
- Arduino CLI (automatically installed via APT on Debian/LMDE if missing).
- ARM GNU toolchain; the pinned Arduino core supplies the toolchain for
  the display examples. A system bare-metal toolchain is useful for the
  generic template.
- Arduino GIGA R1 WiFi and GIGA Display Shield for the graphics examples.
- `dfu-util`, `lsusb` and suitable USB permissions for hardware flashing.

On Debian/LMDE, `configure.sh` installs missing host packages and Arduino
CLI through APT. It runs Arduino installation and compilation as the
regular user, using sudo only for system packages. If APT has no
`arduino-cli` candidate, it downloads the pinned official upstream
Arduino CLI 1.6.0 Debian package for the supported host architecture,
verifies its SHA-256 digest and installs the local package with APT.
It does not add testing or unstable package repositories.

For other distributions, install the host tools and Arduino CLI manually
and pass `--no-apt`. See the [Arduino CLI installation guide](https://docs.arduino.cc/arduino-cli/installation/).

### Pinned Arduino dependencies

| Component | Version |
| --- | --- |
| ArduinoCore-mbed GIGA | 4.6.0 |
| Arduino ARM GCC toolchain | 7-2017q4 |
| Adafruit BusIO | 1.17.4 |
| Adafruit GFX Library | 1.12.6 |
| Arduino_GigaDisplay_GFX | 1.2.0 |
| U8g2 | 2.36.19 |

U8g2 is retained for catalog experiments; the current display examples
do not link it.

## Quick start

Run the following commands as your normal user from the repository root:

```bash
git clone git@github.com:agguro/asm-arduino-giga.git
cd asm-arduino-giga

./configure.sh
```

This single command installs missing host/Arduino dependencies, builds
or resumes the catalog for both processors, then imports the central
display libraries. It does not flash the board. Existing differing Arduino
versions and imported library files are protected against replacement.

### Configuration options

| Option | Effect |
| --- | --- |
| `--help` | Show all modes and options |
| `--install-only` | Install missing host and Arduino dependencies |
| `--build-only` | Build or resume the local catalog |
| `--import-only` | Import an existing catalog |
| `--check` | Check installed versions and central library inputs without writes |
| `--list` | List discovered libraries |
| `--display-only` | Import the display profile (default) |
| `--all-profiles` | Also import all successful library profiles |
| `--catalog PATH` | Select a different catalog location |
| `--cores LIST` | Select m7, m4 or m7,m4 for catalog generation |
| `--scope SCOPE` | Select all, core or user libraries for catalog generation |
| `--min-free-gib N` | Minimum available disk space during generation |
| `--import-only --dry-run` | Preview an import without writing files |
| `--replace` | Explicitly permit changing Arduino versions and back up conflicting imports |
| `--no-apt` | Skip installing system packages; require existing Arduino CLI |
| `--yes` | Pass -y to APT for unattended package installation |

The catalog generator defaults to the repository's `catalog/4.6.0/`
directory, regardless of the current working directory. It preserves
compiler intermediates, generated assembly, object files and logs for
inspection and resumes matching successful profiles. If dependency
versions or source files change, use a fresh catalog to avoid reusing
stale build results.

The importer reads the original link order separately for each processor.
The central display profiles must exist for both cores before building
the current examples.

See [central library management](README-central-libraries.md) for further
details. The default configuration uses the standard Arduino directories
under your home directory. If these differ, configure the scripts and
Makefiles consistently.

## Examples

| Project | M7 | M4 | Framebuffer arrangement |
| --- | --- | --- | --- |
| `hello-world`, `TEST=m7` | Arduino/Mbed display application | Not needed by the application | One display application |
| `hello-world`, `TEST=m4` | Arduino/Mbed boot-only application | Arduino/Mbed display application | One display application |
| `hello-world-shared` | Arduino/Mbed display initialization and rendering | Bare-metal rendering | Shared RGB565 framebuffer |
| `hello-world-layers` | Arduino/Mbed display initialization and layer 1 | Bare-metal rendering to layer 2 | Two independent RGB565 framebuffers |
| [`logo`](examples/logo/README.md) | Arduino/Mbed initialization, direct assembly image rendering | Not used | Active RGB565 framebuffer |

In the shared and layered examples, the M7 initializes the common
display hardware and SDRAM. A small descriptor in reserved D2 SRAM
passes the framebuffer location to the M4. M7 cache maintenance is
performed before handing ownership or access to the second core.

The layered example enables both LTDC hardware layers simultaneously,
using black as the transparent color on the upper layer. No RPC or
software framebuffer composition is needed.

The `logo` example embeds a 400 × 400 RGB565 image directly in flash
using GNU as `.incbin`. The M7 clears the active framebuffer and writes
all 160,000 pixels in assembly, centred on a black background. The
image data occupies 320,000 bytes. It handles the native display
orientation and cleans the M7 data cache before LTDC scanout. No M4
application is started by the logo program, and no GFX drawing functions
or image decoder are needed for successful rendering.

<img src="examples/logo/assets/logo.webp" width="160" alt="Original logo used in the direct framebuffer example">

See the [logo example](examples/logo/README.md) for asset regeneration
and implementation details.

### Build and validate

The following commands build the images and check their flash layout,
reset vectors, binary size and, for the dual-core display examples,
reserved D2 RAM requirements. They do **not** flash the board.

```bash
make -C examples/hello-world TEST=m7 check
make -C examples/hello-world TEST=m4 check
make -C examples/hello-world-shared check
make -C examples/hello-world-layers check
make -C examples/logo check
```

### Flash and run

Connect the GIGA and its Display Shield. Close other serial monitors.
Keep a known-good firmware backup before programming the board; see the
[template documentation](template/README.md) for DFU backup instructions.

If the Arduino USB runtime is unavailable, double-press RESET to enter
the Arduino DFU bootloader.

**M7 display application:**

```bash
make -C examples/hello-world TEST=m7 flash-run
```

Expected display: `hello from m7`. This profile flashes the M7 image only.

**M4 display application:**

```bash
make -C examples/hello-world TEST=m4 flash-run
```

Expected display: `hello from m4`. This profile flashes both the M7 boot
application and the M4 display application.

**Shared framebuffer:**

```bash
make -C examples/hello-world-shared flash-run
```

**Independent framebuffers:**

```bash
make -C examples/hello-world-layers flash-run
```

Both dual-core examples are designed to show both messages.

**Centred logo (M7 only):**

```bash
make -C examples/logo flash-run
```

Expected display: the original logo at its native 400 × 400 size,
centred on a black background. Only the M7 firmware partition is flashed;
the M4 partition is left unchanged.

The `flash-run` target builds, checks, writes and verifies the selected images, then requests
DFU leave. `flash` alone leaves the device in DFU after verification.
Use `make check` first to diagnose build or image issues without touching
the hardware. If multiple GIGAs are attached, select the intended device
with `SERIAL=...` as documented in the template.

## Firmware memory layout

The examples use the Arduino GIGA 50/50 application partition profile:

| Region | Start | End (exclusive) | Capacity |
| --- | --- | --- | ---: |
| Bootloader and reserved | `0x08000000` | `0x08040000` | 256 KiB |
| Cortex-M7 application | `0x08040000` | `0x08100000` | 768 KiB |
| Cortex-M4 application | `0x08100000` | `0x08200000` | 1024 KiB |

The flashing scripts target the application partitions; they do not
write the bootloader, change option bytes, or mass-erase the device.
The shared and layered examples reserve the final 16 KiB of D2 SRAM
for the M4's mailbox and bare-metal RAM; their build checks reject
overlap with allocated M7 sections.

## Create a new assembly project

The generic template is bare-metal by default. It contains independent
startup and linker support for the two cores and deliberately has no
display application.

```bash
cp -a template examples/my-project
make -C examples/my-project check
```

For an optional M7 Arduino/Mbed runtime, copy
`config.mk.example` to `config.mk` in the new project and implement its
`setup()` and `loop()` entry points in assembly. The M4 remains bare-metal
unless a different runtime is explicitly configured.

The example configurations resolve the central `lib/` directory and can
be overridden with `GIGA_LIBDIR=/absolute/path/to/lib`. Select a different
toolchain with `CROSS=/path/to/arm-none-eabi-` where appropriate.

## Development and generated files

- `make clean` removes the selected project's generated build directory.
- `make check` validates images without USB writes.
- `make disasm`, `make symbols` and `make info` help inspect the firmware.
- The catalog, imported binaries and metadata, firmware images, object
  files and device backups are ignored by Git.
- Keep the logo WebP and `.rgb565` input asset under version control; the
  latter is image data embedded into the application, not generated firmware.
- Keep source files (.s, .inc, .ld), Makefiles, project configurations and
  documentation under version control.

The original 4.6.0 catalog build completed 46 library/core combinations
successfully (23 libraries on each core). All four application build
configurations passed the local image checks after migration to the
central library layout. The logo example was subsequently built and
confirmed on the physical GIGA Display Shield on its first run.
Successful compilation alone does not establish hardware or display
correctness.

## License

The project's original source code and tools are licensed under the
[Apache License, Version 2.0](LICENSE).

The Arduino core, Mbed runtime, display libraries, and other third-party
dependencies remain subject to their own licenses. They are generated or
imported locally and are not redistributed as part of this repository.
The original logo image remains the property of its owner.
