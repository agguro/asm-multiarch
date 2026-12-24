// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Belgian Rijksregister number checksum.
// Author:       Template by agguro (2012)
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "validation/mod97.inc"
    .macro  check_number
    mov     x19, x0                 // Retain original for second attempt
    complement_check
    b.cc    .Lvalid
    mov     x0, x19
    complement_check 2000000000
.Lvalid:
    .endm
    modulo_program "berrn", "Belgian Rijksregister number check in GNU assembly.", 11, "Belgian Rijksregister number"
