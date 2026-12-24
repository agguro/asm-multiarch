# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Show a bounded CGI POST body as character and hexadecimal rows.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .equ    MAX_BODY, 5120
    .equ    COLUMNS, 16

    .section .rodata
limited:
    .ascii  "Content-type: text/html\n\nThis file is to long, sorry"
limited_end:

    .include "../dump.inc"
