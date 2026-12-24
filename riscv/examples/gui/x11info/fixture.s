# =============================================================================
# Project:      asm-linux-maintenance
# File:         fixture.s
# Description:  Resolve a synthetic display name without using a desktop.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "../display.inc"
    .section .rodata
name:
    .asciz  "fixture"
    .section .text
# Accept NULL only. Return a borrowed string in a0, no other changes.
    entry   XDisplayName
    bnez    a0, .Linvalid
    lla     a0, name
    ret
    .size   XDisplayName, .-XDisplayName

    .section .note.GNU-stack,"",@progbits
