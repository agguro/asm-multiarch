# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Extract a DOCX container into a separate directory.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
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

    .equ    wait_selector, -1
    .macro  build_arguments
    pushq   $0
    argument destination
    argument option
    argument archive
    argument name
    .endm
    .include "../launch.inc"
