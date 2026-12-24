// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Extract a DOCX container into a separate directory.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .rodata
command:
    .asciz  "/usr/bin/unzip"
name:
    .asciz  "unzip"
archive:
    .asciz  "testdoc.docx"
option:
    .asciz  "-d"
destination:
    .asciz  "testdoc.docx-unzip"

    .equ    WAIT_SELECTOR, -1
    .macro  build_arguments
    str     xzr, [x1, #-8]!
    argument destination
    argument option
    argument archive
    argument name
    .endm
    .include "../launch.inc"
