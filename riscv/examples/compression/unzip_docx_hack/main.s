# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Extract a DOCX container into a separate directory.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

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
    addi    a1, a1, -8
    sd      zero, 0(a1)
    argument destination
    argument option
    argument archive
    argument name
    .endm
    .include "../launch.inc"
