// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Show a bounded CGI POST body as character and hexadecimal rows.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .equ    MAX_BODY, 1048576
    .equ    COLUMNS, 32
    .equ    SEPARATE_NIBBLES, 1

    .section .rodata
limited:
    .ascii  "Content-type: text/html\n\nThis file is too long, sorry."
    .equ    LIMITED_LEN, .-limited

    .include "../dump.inc"
