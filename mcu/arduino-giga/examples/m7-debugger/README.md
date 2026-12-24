# M7 register monitor

First cooperative on-device debugger for Arduino GIGA R1 WiFi + Display
Shield. The register snapshot, raw HID key processing, run-state control and graphics
are ARM GNU-as. The M7 uses a small C++ ABI bridge to the existing USBHostGiga
library and the existing Arduino/Mbed display driver. The M4 is bare metal
and uses the existing GNU-as rasterizer. No laptop or external debug probe
is required while running.

## Build and flash

Use Arduino CLI with the installed GIGA Mbed core (4.6.0), the
Arduino_GigaDisplay_GFX library, the same ARM GNU toolchain and 50/50 flash
split as before. The build reuses the pinned USBHostGiga checkout created by
examples/usb-keyboard. The M7 is now built by Arduino CLI; the M4 remains
directly assembled/linked using GNU tools. No imported library directory is
required for this keyboard build. From examples/m7-debugger:

    make test
    make check
    make download-m7
    make download-m4
    make flash-run

Connect the USB keyboard to the GIGA USB-A host port.

Both CPU images are replaced and read-back verified by the shared DFU
script. Retain the backups of the previous images. No option bytes are
modified. Use CROSS=... to override the default Arduino ARM toolchain.

## Expected display

Two columns of register names and eight-digit hexadecimal values.
R0 is the live test value, R1-R12 contain a deliberately recognizable test
pattern, and SEQ is the number of published snapshots. While running, one
demo instruction executes per second. M7 waits for M4 to acknowledge the
previous snapshot before executing another instruction, but keeps servicing USB.

    R0  00000001     R12       CCCCCCCC
    R1  11111111     SP        ........
    R2  22222222     LR        ........
    ...
    R10 AAAAAAAA     FAULTMASK ........
    R11 BBBBBBBB     SEQ       00000001

The actual stack, return address, capture PC and status registers depend
on the linked firmware and runtime. NZCV is deliberately set to 0110 by
the test workload. M4 independently checks the R1-R12 pattern and NZCV,
and displays REGISTER PATTERN PASS (green) or FAIL (red). PASS is not a
full verification of the special registers; verify the remaining values
manually. The PC value can be compared with one of the four printed
debug_instruction_0 through debug_instruction_3 symbol addresses from make check. A frozen R0/SEQ indicates
that no new snapshots are being accepted; it does not identify the cause.

## Keyboard control

All display text, including the title and key legend, uses scale 2.

| Key | Action |
| --- | --- |
| F6 | Pause the M7 test workload |
| F5 | Resume the workload |
| F10 | Execute exactly one demo instruction, only while paused |
| Space | Toggle pause/resume |

The M4 shows RUNNING (green) or PAUSED (yellow) independently of the
snapshot sequence. During a pause the screen retains the last complete
register snapshot and R0/SEQ stop changing. The resume operation continues
from the same counter. Long key presses do not repeatedly toggle the state.
If pause and resume are pressed in the same report, pause takes priority.

F10 queues one instruction per new keypress (maximum 16 queued; ignored
while running). The sequence advances only when an instruction actually
executes, and PAUSED remains visible. The test sequence cycles through
real non-flag-setting Thumb-2 instructions: ADD R0,#1, ADD R0,#2,
SUB R0,#1 and ADD R0,#1. R0 and PC change accordingly. F5 continues the
same sequence and cancels outstanding queued step requests. F6/Space also
cancel outstanding step requests.

This is a cooperative pause at the test loop boundary, not a hardware halt
of the Cortex-M7: USB host servicing, interrupts and the Mbed runtime must
remain active to receive the resume key. It does not capture an arbitrary
instruction's registers at the instant a key is pressed.

## Snapshot ABI

M7 calls debug_snapshot from a privileged thread at a known program point.
The routine first saves r0-r12 and LR (56 bytes), then reads xPSR and
privileged special registers. It reconstructs the original active SP and
corrects whichever stack bank is active before saving another 32 bytes
of metadata. The published 23 words are r0-r12, SP, LR, PC, xPSR, MSP,
PSP, CONTROL, PRIMASK, BASEPRI, FAULTMASK. PC is the address of the last completed demo instruction (the 32-bit
instruction immediately before the 32-bit BL debug_snapshot); LR is the
actual instrumentation return address. The assembler asserts the 8-byte
call-site layout. Do not call this specialised snapshot routine from an
uninstrumented location and interpret PC as a general hardware sample. xPSR is the
MRS-readable value, not an exception-stacked xPSR. The snapshots are
cooperative and not an asynchronous sample of an arbitrary instruction.

The routine restores r0-r12, LR, SP and APSR_NZCVQ/GE before returning.
It does not change interrupt masks, CONTROL or the FPU state. Interrupts
are not disabled, so the special-register reads are sequential, not a
hardware-atomic debug stop. No FPU registers are captured in this version.

## Shared SRAM and display ownership

- 0x30044000: descriptor, with native framebuffer pointer/dimensions.
- +32: M7 sequence; +36: M7 running/paused state, same M7-owned cache line.
- +64: M4 acknowledgement, separate M4-owned cache line.
- +96: 23 words, 96-byte reserved payload.
- M4 private RAM starts at 0x30044500 (same as m4-draw).
- M7 cleans the payload then publishes the sequence; M4 copies before
  acknowledging. M7 invalidates only the acknowledgement line before
  deciding whether it may update the payload.
- M7 hands the framebuffer to M4 after clearing and cache handover.
  M4 updates the value fields in RGB565 using the existing word-access
  primitives. LTDC scans the same framebuffer continuously.

## Verification and limitations

The initial monitor passed the physical GIGA register-pattern test on
2026-12-22 (user reported REGISTER PATTERN PASS). The keyboard extension has
passed physical pause/resume on the GIGA (2026-12-22). The F10 extension
passed five local reference-model tests and LLVM syntax checks for the staged
M7 and M4 assembly; the user confirmed F10 single stepping and the scale-two display work on the\nphysical GIGA on 2026-12-22. No external hardware debugger was used.

No hardware single-step, breakpoint, arbitrary memory access or exception
capture is implemented yet. The F10 facility steps only this explicitly
instrumented demo sequence; USB servicing and instrumentation instructions
continue to execute. The R1-R12 pattern and NZCV are preserved between demo
steps, and R0/phase are persistent. It is not a general saved CPU context. M4 cannot directly read the
internal core registers of a noncooperating M7. The live counter and test
pattern are the first verification target.
