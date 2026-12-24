// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Show a bounded CGI POST body as character and hexadecimal rows.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .equ    MAX_BODY, 5120
    .equ    COLUMNS, 16

    .section .rodata
limited:
    .ascii  "Content-type: text/html\n\nThis file is to long, sorry"
    .equ    LIMITED_LEN, .-limited

    .include "../dump.inc"
