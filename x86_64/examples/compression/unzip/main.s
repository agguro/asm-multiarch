# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Extract example.zip and replace existing files.
# Author:       agguro (2023), original NASM example
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .rodata
command:
    .asciz  "/usr/bin/unzip"
option:
    .asciz  "-o"
archive:
    .asciz  "example.zip"

    .equ    wait_selector, 0
    .macro  build_arguments
# As in the original, envp[0] also terminates argv.
    argument archive
    argument option
    argument command
    .endm
    .include "../launch.inc"
