# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Show a bounded CGI POST body as character and hexadecimal rows.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .equ    MAX_BODY, 1048576
    .equ    COLUMNS, 32
    .equ    SEPARATE_NIBBLES, 1

    .section .rodata
limited:
    .ascii  "Content-type: text/html\n\nThis file is too long, sorry."
limited_end:

    .include "../dump.inc"
