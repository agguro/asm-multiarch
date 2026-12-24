# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Wait without echo until stdin supplies a line feed. Select
#               archive chunks or the subtree byte loop at assembly time.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .rodata
prompt:
    .ascii  "Press ENTER to exit..."
prompt_end:
    .equ    WAIT_ENTER, 1

    .include "macros/key_wait.inc"
