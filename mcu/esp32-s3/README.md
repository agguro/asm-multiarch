# asm-esp32-s3

GNU assembler development environment for the Espressif
ESP32-S3 microcontroller, based on the Xtensa LX7 architecture.

## Repository layout

| Directory | Description |
| --- | --- |
| `tools/x86_64/` | Native Linux host tools |
| `firmware/` | Planned bare-metal Xtensa firmware |

## Host tools

- ESP32-S3 chip identification
- ESP32-S3 monitor
- ESP32-S3 synchronization

The initial implementation contains x86_64 Linux host tools.
Native Xtensa firmware development will be added separately.

## License

Apache License, Version 2.0.

## Maintainer

agguro
