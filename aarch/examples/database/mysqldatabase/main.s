// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Stream database names from SHOW DATABASES.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .rodata
query:
    .asciz  "show databases"
    .include "../rows.inc"
