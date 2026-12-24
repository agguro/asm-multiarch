# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Wait without echo until stdin supplies a line feed. Select
#               archive chunks or the subtree byte loop at assembly time.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .rodata
prompt:
    .ascii  "Press ENTER to exit..."
    .equ    prompt_size, .-prompt
    .equ    WAIT_ENTER, 1

    .include "macros/key_wait.inc"
