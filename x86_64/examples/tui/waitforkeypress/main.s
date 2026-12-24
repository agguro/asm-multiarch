# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Wait without echo for the first nonempty read. Select
#               archive chunks or the subtree byte loop at assembly time.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .rodata
prompt:
    .ascii  "Press any key to exit..."
    .equ    prompt_size, .-prompt
    .equ    WAIT_ENTER, 0

    .include "macros/key_wait.inc"
