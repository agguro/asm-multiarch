# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Recursively archive the example directory.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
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

    .equ    wait_selector, -1
    .macro  build_arguments
    pushq   $0
    argument source
    argument archive
    argument option
    argument name
    .endm
    .include "../launch.inc"
