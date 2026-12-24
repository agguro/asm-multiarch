# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Belgian bank account number checksum.
# Author:       Template by agguro (2012)
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "validation/mod97.inc"
    .macro  check_number
    raw_check
    .endm
    modulo_program "bebankacc", "Belgian bank account number check in GNU assembly.", 12, "Belgian bank account number"
