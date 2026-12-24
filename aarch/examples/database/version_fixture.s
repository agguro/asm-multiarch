// =============================================================================
// Project:      asm-linux-maintenance
// File:         version_fixture.s
// Description:  Supply a synthetic version for an isolated dynamic link test.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .rodata
version:
    .asciz  "fixture-8.5"

    .section .text
    .p2align 2

// No arguments. Return a static string in x0. No other state changes.
    .global mysql_get_client_info
    .type   mysql_get_client_info, %function
mysql_get_client_info:
    adr     x0, version
    ret
    .size   mysql_get_client_info, .-mysql_get_client_info

    .section .note.GNU-stack,"",%progbits
