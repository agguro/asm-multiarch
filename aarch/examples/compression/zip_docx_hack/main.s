// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Recursively archive the example directory.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .rodata
command:
    .asciz  "/usr/bin/zip"
name:
    .asciz  "zip"
option:
    .asciz  "-r"
archive:
    .asciz  "example.zip"
source:
    .asciz  "example/"

    .equ    WAIT_SELECTOR, -1
    .macro  build_arguments
    str     xzr, [x1, #-8]!
    argument source
    argument archive
    argument option
    argument name
    .endm
    .include "../launch.inc"
