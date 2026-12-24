// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Recursively archive the example directory.
// Author:       agguro (2023), original NASM example
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .rodata
command:
    .asciz  "/usr/bin/zip"
option:
    .asciz  "-r"
archive:
    .asciz  "example.zip"
source:
    .asciz  "example/"

    .equ    WAIT_SELECTOR, 0
    .macro  build_arguments
    str     xzr, [x1, #-8]!
    argument source
    argument archive
    argument option
    argument command
    .endm
    .include "../launch.inc"
