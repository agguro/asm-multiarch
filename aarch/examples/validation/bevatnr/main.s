// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Belgian VAT number checksum.
// Author:       Template by agguro (2012)
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "validation/mod97.inc"
    .macro  check_number
    complement_check
    .endm
    modulo_program "bevatnr", "Belgian VAT number check in GNU assembly.", 10, "Belgian VAT number"
