# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Show a bounded CGI POST body as character and hexadecimal rows.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    max_body, 5120
    .equ    columns, 16

    .section .rodata
limited:
    .ascii  "Content-type: text/html\n\nThis file is to long, sorry"
    .equ    limited_len, .-limited

    .include "../dump.inc"
