// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Request one server-generated UUID.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .rodata
query:
    .asciz  "select uuid()"
    .include "../rows.inc"
