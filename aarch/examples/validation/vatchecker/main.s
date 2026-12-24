// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Fetch a synthetic VAT response from a local HTTP fixture.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .macro  prepare
    .endm
    .macro  emit
    // Forward the complete binary response including HTTP headers.
    mov     w0, #STDOUT
    mov     x1, x20
    mov     x2, x21
    bl      write_span
    tbnz    x0, #63, .Lfailure
    .endm
    .include "../vat_get.inc"
