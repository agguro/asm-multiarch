# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Belgian Rijksregister number checksum.
# Author:       Template by agguro (2012)
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "validation/mod97.inc"
    .macro  check_number
    mv      s1, a0                  # Retain original for second attempt
    complement_check
    beqz    a1, .Lvalid
    mv      a0, s1
    complement_check 2000000000
.Lvalid:
    .endm
    modulo_program "berrn", "Belgian Rijksregister number check in GNU assembly.", 11, "Belgian Rijksregister number"
