# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Stream database names from SHOW DATABASES.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .rodata
query:
    .asciz  "show databases"
    .include "../rows.inc"
