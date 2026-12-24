// =============================================================================
// Project:      asm-linux-maintenance
// File:         fixture.s
// Description:  Resolve a synthetic display name without using a desktop.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "../display.inc"
    .section .rodata
name:
    .asciz  "fixture"
    .section .text
// Accept NULL only. Return a borrowed string in x0, no other changes.
    entry   XDisplayName
    cbnz    x0, .Linvalid
    adr     x0, name
    ret
    .size   XDisplayName, .-XDisplayName

    .section .note.GNU-stack,"",%progbits
