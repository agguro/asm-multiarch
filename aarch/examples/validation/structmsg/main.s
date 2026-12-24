// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Structured message checksum.
// Author:       Template by agguro (2012)
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "validation/mod97.inc"
    .macro  check_number
    raw_check
    .endm
    modulo_program "structmsg", "Structured message check in GNU assembly.", 12, "Structured message"
