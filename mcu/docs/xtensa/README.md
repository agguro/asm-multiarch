# asm-linux-xtensa

A collection of pure bare-metal assembly language implementations and low-level routines targeted at the **Xtensa** architecture (Tensilica cores, powering ESP32 and ESP32-S3 microcontrollers). 

## Design Principles
* **No Standard Library:** Zero C runtime dependencies (`-nostdlib`, `-ffreestanding`).
* **ABI & Stack Alignment Proof:** Designed for robust, predictable low-level execution.
* **Direct Register Control:** Manual configuration of peripherals, memory layout, and system boot sequences.
