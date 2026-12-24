# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Recursively archive the example directory.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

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
    addi    a1, a1, -8
    sd      zero, 0(a1)
    argument source
    argument archive
    argument option
    argument name
    .endm
    .include "../launch.inc"
