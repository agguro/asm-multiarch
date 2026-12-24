# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Show a bounded CGI POST body as character and hexadecimal rows.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    max_body, 1048576
    .equ    columns, 32
    .equ    separate_nibbles, 1

    .section .rodata
limited:
    .ascii  "Content-type: text/html\n\nThis file is too long, sorry."
    .equ    limited_len, .-limited

    .include "../dump.inc"
