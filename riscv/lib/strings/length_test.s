# =============================================================================
# Project:      asm-linux-maintenance
# File:         length_test.s
# Description:  Check string bounds, prefix masking and optional vector use.
# Architecture: RISC-V 64 | Linux RV64GC LP64D process entry
# =============================================================================

    .include "linux.inc"
    .equ    SYS_MPROTECT, 226
    .equ    REGION, 65536
    .equ    AT_HWCAP, 16
    .equ    HWCAP_V, 1 << 21

    .section .bss
    .balign REGION
    .skip   REGION
guard:
    .skip   REGION

    .section .text
    .p2align 2

# One argument requests the vector test. Check auxv first and exit 77
# if unavailable. Exit 2 on protection failure, 1 on mismatch, else 0.
# s0-s5 hold state across the psABI calls.
    .global _start
    .type   _start, @function
_start:
    mv      s0, sp
    ld      t0, 0(sp)
    addi    s1, t0, -1
    beqz    s1, .Lprotect
    slli    t0, t0, 3
    add     t0, sp, t0
    addi    t0, t0, 16
.Lenv:
    ld      t1, 0(t0)
    addi    t0, t0, 8
    bnez    t1, .Lenv
.Laux:
    ld      t1, 0(t0)
    beqz    t1, .Lunsupported
    ld      t2, 8(t0)
    addi    t0, t0, 16
    li      t3, AT_HWCAP
    bne     t1, t3, .Laux
    li      t3, HWCAP_V
    and     t2, t2, t3
    beqz    t2, .Lunsupported
.Lprotect:
    lla     s2, guard
    mv      a0, s2
    li      a1, REGION
    li      a2, 0
    li      a7, SYS_MPROTECT
    ecall
    bnez    a0, .Lerror
    li      s3, 16
.Lposition:
    lla     t0, guard
    addi    t1, t0, -512
    li      t2, 0x0101010101010101
.Lfill:
    sd      t2, 0(t1)
    addi    t1, t1, 8
    bltu    t1, t0, .Lfill
    addi    s2, s2, -1
    sb      zero, 0(s2)
    li      s4, 0
.Lcase:
    sub     s5, s2, s4
    sb      zero, -1(s5)            # False positive before the pointer
    mv      a0, s5
    call    strlen
    bne     a0, s4, .Lfail
    mv      a0, s5
    call    strlen32
    bne     a0, s4, .Lfail
    beqz    s1, .Lnext
    mv      a0, s5
    call    strlen_vector
    bne     a0, s4, .Lfail
.Lnext:
    bne     s0, sp, .Lfail
    li      t0, 128
    sb      t0, -1(s5)
    addi    s4, s4, 1
    li      t0, 258
    bltu    s4, t0, .Lcase
    addi    s3, s3, -1
    bnez    s3, .Lposition
    li      a0, 0
    j       .Lexit
.Lunsupported:
    li      a0, 77
    j       .Lexit
.Lerror:
    li      a0, 2
    j       .Lexit
.Lfail:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
