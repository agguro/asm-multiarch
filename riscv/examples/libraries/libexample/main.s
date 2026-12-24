# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Source:       nasm-archive/examples/libraries/libexample.asm
# Description:  Call a static archive and inspect shared library data.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .section .data.rel.ro,"aw",@progbits
    .balign 8
version:
    .quad   versionstring1          # Dynamic loader resolves the exported object

    .section .text
    .p2align 2
# Linux entry. Print three lines, verify borrowed addresses and flush
# buffered output before raw exit. Exit 1 for any failed check.
    .global _start
    .type   _start, @function
_start:
    call    writestring
    bltz    a0, .Lfailed
    call    getversion
    beqz    a0, .Lfailed
    lla     s1, version
    ld      s1, 0(s1)
    call    getversionstring1
    bne     a0, s1, .Lfailed
    call    getversionstring2
    beqz    a0, .Lfailed
    beq     a0, s1, .Lfailed
    call    printversionstring1
    bltz    a0, .Lfailed
    call    printversionstring2
    bltz    a0, .Lfailed
    mv      a0, zero
    call    fflush
    snez    a0, a0
    j       .Lexit
.Lfailed:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
