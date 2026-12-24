# =============================================================================
# Project:      asm-linux-maintenance
# File:         pointer_probe.s
# Description:  Distinguish borrowed mutable slots from a value snapshot.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .section .data
    .balign 8
pointer:
    .quad   bytes
length:
    .quad   2
bytes:
    .ascii  "ab"

    .section .text
    .p2align 2
# Linux entry. Require slot identity, subsequent value semantics and
# setter write-through. Return 1 on any discrepancy.
    .global _start
    .type   _start, @function
_start:
    lla     s1, pointer
    lla     s2, length
    lla     s3, bytes
    mv      a0, s1
    mv      a1, s2
    call    SetStringPointer
    call    GetStringPointer
    .if REDIRECT
    bne     a0, s1, .Lfail
    mv      a2, s2
    .else
    la      a2, hellostring.pointer
    bne     a0, a2, .Lfail
    la      a2, hellostring.length
    .endif
    bne     a1, a2, .Lfail
    addi    a2, s3, 1
    sd      a2, 0(s1)
    li      a2, 1
    sd      a2, 0(s2)
    call    GetString
    addi    a2, s3, REDIRECT
    bne     a0, a2, .Lfail
    li      t6, 2-REDIRECT
    bne     a1, t6, .Lfail
    mv      a0, s3
    mv      a1, zero
    call    SetString
    call    GetString
    bne     a0, s3, .Lfail
    bnez    a1, .Lfail
    ld      a2, 0(s2)
    li      t6, 1-REDIRECT
    bne     a2, t6, .Lfail
    ld      a2, 0(s1)
    addi    a3, s3, 1-REDIRECT
    bne     a2, a3, .Lfail
    mv      a0, zero
    j       .Lexit
.Lfail:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
