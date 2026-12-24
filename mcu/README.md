# asm-mcu

Multi-architecture assembly programming collection for
microcontrollers and bare-metal CPU platforms.

## Platforms

| Platform | Architecture |
| --- | --- |
| [Arduino GIGA](arduino-giga/) | ARM Cortex-M7/M4 |
| [ATmega328P](atmega328p/) | AVR |
| [ATtiny85](attiny85/) | AVR (historical research) |
| [ESP32-C3](esp32-c3/) | RISC-V RV32 |
| [ESP32-S3](esp32-s3/) | Xtensa LX7 |

## Repository management

Each platform is maintained in an independent Git repository
and integrated here using Git subtrees without squashing.

Development and validation take place in the individual
platform repositories before integration.

Each platform retains its own documentation, build system,
license and commit history.

## Maintainer

agguro
