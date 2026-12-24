# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Belgian ID card checksum.
# Author:       Template by agguro (2012)
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "validation/mod97.inc"
    .macro  check_number
    raw_check
    .endm
    modulo_program "beid", "Belgian ID card check in GNU assembly.", 12, "Belgian ID card"
