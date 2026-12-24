# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Request one server-generated UUID.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .rodata
query:
    .asciz  "select uuid()"
    .include "../rows.inc"
