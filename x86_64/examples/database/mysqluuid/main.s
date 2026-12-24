# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Request one server-generated UUID.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .rodata
query:
    .asciz  "select uuid()"
    .include "../rows.inc"
