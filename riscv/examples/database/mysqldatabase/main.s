# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Stream database names from SHOW DATABASES.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .rodata
query:
    .asciz  "show databases"
    .include "../rows.inc"
