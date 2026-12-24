// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Belgian SIS card number checksum.
// Author:       Template by agguro (2012)
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "validation/mod97.inc"
    .macro  check_number
    raw_check
    .endm
    modulo_program "besiscard", "Belgian SIS card number check in GNU assembly.", 10, "Belgian SIS card number"
