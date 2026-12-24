**Central libraries workflow:** see [../README-central-libraries.md](../README-central-libraries.md). This supersedes older per-project import instructions.

# GIGA R1 WiFi - dual-core GNU assembler template

STM32H747, Cortex-M7 + Cortex-M4. Linux, GNU make, GNU assembler and linker,
DFU. No Arduino sketch, Arduino CLI, Python or Meson is needed for the
default bare-metal build. The optional Mbed profile reuses previously
compiled libraries; it does not compile C/C++ source.

## Layout

- src/m7.s and src/m4.s: independent core application entry functions.
- src/*.m7.s and src/*.m4.s: additional core-specific modules.
- src/common/*.s: common routines assembled separately for both cores.
- src/common/startup.s: minimal shared vector/reset/data/BSS startup.
- include/: core-specific and shared constants/macros.
- linker/m7.ld, linker/m4.ld, linker/sections.ld: two independent memory maps.
- Repository-root lib/m7/, lib/m4/, lib/common/: optional prebuilt libraries.
- build/ and backups/: generated outputs; backups survive make clean.

The default firmware is intentionally empty: M7 requests M4 boot using
volatile registers, then both cores idle. It does NOT display anything.
It does not initialize system clocks, USB CDC, display, FPU or an RTOS.
Interrupts are masked; before using interrupts replace the relevant vector
entries and enable them deliberately. Before using floating-point instructions,
enable the FPU in the startup code. There is no shared-memory/cache protocol.
The startup assumes entry from the Arduino bootloader or hardware reset.
The registers used to start M4 are documented in ST RM0399 and CMSIS device
headers; physical execution must be verified on a board. No option bytes
are changed. Existing Arduino boot configuration is assumed.

## Install / build

    make setup
    make udev
    make
    make check

On a machine with tools and USB permissions already installed, just use
make. A different toolchain can be selected with CROSS=/path/arm-none-eabi-.
Use make clean when changing toolchains, profiles or removing common sources.

The 50/50 application split (not 50/50 of all physical flash) is fixed:

| Region | Start | End (exclusive) | Bytes |
|---|---|---|---:|
| Bootloader/reserved | 0x08000000 | 0x08040000 | 262144 |
| M7 | 0x08040000 | 0x08100000 | 786432 |
| M4 | 0x08100000 | 0x08200000 | 1048576 |
| External raw QSPI | 0x90000000 | 0x91000000 | 16777216 |

The default M7 uses AXI SRAM at 0x24000000 (512 KiB) and M4 uses D2 SRAM
at 0x30000000 (288 KiB). An alternative runtime may use different or
overlapping RAM; check the linker maps before combining profiles.

## Upload / download

    make download
    make flash
    make verify

For the initial backup enter the Arduino bootloader if necessary:
double-press RESET, not BOOT0, then retry. The DFU script attempts a
1200-baud touch only for a confirmed GIGA runtime serial device.
The default bare-metal application does not implement USB CDC, so after
flashing it you must use double RESET to re-enter the bootloader.

make flash checks ELF load addresses, binary sizes, binary/ELF equivalence
and reset vectors. It writes M4 first, then M7, reads both back and compares
them. It deliberately remains in DFU so verification occurs before execution.
Press RESET once after successful verification to start the application.

make flash-m7 or make flash-m4 writes and verifies only that partition.
M7 may start the already-existing M4 program after reset; use make flash
for a matched pair. No mass erase, external flash write or bootloader write
is performed. Always keep a known-good backup before changing firmware.

make download reads the entire internal flash and raw external QSPI to
a unique backups/ directory, plus partitions, DFU descriptors and checksums.
A protected or unsupported read is retained as .partial if present, and
the action returns failure. If full internal read fails, individual regions
are attempted. These are firmware memory backups, not RAM, OTP or option-byte
dumps. The Arduino DFU alt 2 filesystem view and alt 3 boot information are
not separate physical flash chips; neither is written.

If multiple boards are connected, disconnect all but the target, or use
SERIAL=... and PORT=/dev/ttyACM0 as appropriate. All writes in one invocation
are constrained to the selected DFU serial.

## Existing display libraries / Mbed profile

The default bare-metal program is a separate starting point; it is not the
previous Hello World application. For an M7 runtime-based lab, copy
config.mk.example to config.mk, run ./configure.sh from the repository root,
and replace src/m7.s with your current M7 setup()/loop() assembly.
Copy its matching display.inc and core include into include/. The config
shows the exact display library ordering used in the earlier Hello World.

Use the linker script and build objects generated for Cortex-M7 and the
50_50 split (ArduinoCore-mbed 4.6.0 and toolchain 7-2017q4 in the prior lab).
Do not assume the previous single-core linker script or variant.o sets
the correct M4 boot address. A runtime-based M4 needs its own matching
runtime objects/linker script; it must not reuse M7 core.a or libmbed.a.
The example uses bare M4 and leaves any optional M4 runtime configuration
to the lab. To make a runtime M7 start M4, call the template's boot_m4
helper from setup() (or the matching dual-core runtime bootM4 function);
check RAM ownership first.

The core-specific make variables permit either link driver (ld or g++).
M7_LIB_DEPS/M4_LIB_DEPS list actual dependency files; M7_LIBS/M4_LIBS carry
the link arguments in the previously validated order. Change config and
run make clean, then make check before uploading.

## Reference material

- STM32H745/755 and H747/757 reference manual, RM0399 (ST).
- ArduinoCore-mbed variants/GIGA/variant.cpp (M4 boot method).
- Arduino GIGA Arduino bootloader, DfuSe dfu-util manual.

No ARM toolchain or hardware is included in this repository.
