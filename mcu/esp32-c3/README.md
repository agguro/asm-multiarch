# asm-esp32-c3

GNU assembler development and reverse-engineering environment
for the Espressif ESP32-C3 RISC-V microcontroller.

The repository combines bare-metal firmware, Linux host tools,
hardware documentation and reverse-engineering research.

## Repository layout

| Directory | Description |
| --- | --- |
| `docs/` | Hardware documentation and reference manuals |
| `firmware/hosted/` | Host-loaded bare-metal firmware |
| `firmware/standalone/` | Standalone flashable firmware |
| `reversing/` | ROM dumps, memory maps and research |
| `tools/x86_64/` | Native Linux assembly host tools |

## Firmware examples

- GPIO and LED control
- Serial communication
- USB serial communication
- OLED graphics and text
- Framebuffer manipulation
- Hosted kernel examples

## Linux host tools

- ESP32-C3 host loader
- Firmware image generator
- Bootloader checksum calculator

## Toolchains

Depending on the example:

- GNU Binutils for x86_64 Linux
- RISC-V GNU bare-metal toolchain
- Espressif RISC-V toolchain
- GNU Make
- Python 3
- esptool for hardware flashing

## Project history

This repository consolidates the original ESP32-C3 research,
the ESP32-C3 firmware and host utilities from
asm-espressif-baremetal, and the historical ESP32-C3
implementations from asm-linux-riscv.

The corresponding Git histories have been preserved.

## Validation

Build and hardware validation are tracked separately.
Successful compilation does not imply hardware validation.

## License

The imported firmware and host tools retain their original
Apache 2.0 license. See LICENSE-Apache-2.0.

Third-party documentation and research artifacts retain
their respective original licensing terms.

## Maintainer

agguro
