# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Recursively archive the example directory.
# Author:       agguro (2023), original NASM example
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .rodata
command:
    .asciz  "/usr/bin/zip"
option:
    .asciz  "-r"
archive:
    .asciz  "example.zip"
source:
    .asciz  "example/"

    .equ    wait_selector, 0
    .macro  build_arguments
    pushq   $0
    argument source
    argument archive
    argument option
    argument command
    .endm
    .include "../launch.inc"
