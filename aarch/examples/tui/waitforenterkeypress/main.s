// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Wait without echo until stdin supplies a line feed. Select
//               archive chunks or the subtree byte loop at assembly time.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .rodata
prompt:
    .ascii  "Press ENTER to exit..."
    .equ    prompt_size, .-prompt
    .equ    WAIT_ENTER, 1

    .include "macros/key_wait.inc"
