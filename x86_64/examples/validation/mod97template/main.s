# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Demonstrate the checksum template with a four-digit input.
# Author:       Template by agguro (2012)
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "validation/mod97.inc"
    .macro  check_number
    raw_check
    .endm
    modulo_program "mod97template", "Synthetic checksum example", 4, "test value"
