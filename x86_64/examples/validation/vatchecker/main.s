# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Fetch a synthetic VAT response from a local HTTP fixture.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .macro  prepare
    .endm
    .macro  emit
    movl    $1, %edi
    movq    %r13, %rsi
    movq    %r14, %rdx
    call    write_span
    testq   %rax, %rax
    js      .Lfailure
    .endm
    .include "../vat_get.inc"
