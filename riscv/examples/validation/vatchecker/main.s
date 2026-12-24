# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Fetch a synthetic VAT response from a local HTTP fixture.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .macro  prepare
    .endm
    .macro  emit
# Forward the complete binary response including HTTP headers.
    li      a0, STDOUT
    mv      a1, s2
    mv      a2, s3
    call    write_span
    bltz    a0, .Lfailure
    .endm
    .include "../vat_get.inc"
