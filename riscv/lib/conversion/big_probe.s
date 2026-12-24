# =============================================================================
# Project:      asm-linux-maintenance
# File:         big_probe.s
# Description:  Place the final source byte immediately before PROT_NONE.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .equ    SYS_MPROTECT, 226
    .equ    REGION, 65536
    .equ    MAX_INPUT, 257
    .equ    SPAN, 336               # Room for 39 limbs and guards
    .section .bss
    .balign 8
result:
    .skip   8 + SPAN
    .balign REGION
source:
    .skip   REGION
guard:
    .skip   REGION

    .section .text
    .p2align 2
# Test invalid sizes with null pointers before reading length-prefixed
# records. Echo the original source after each guarded result. Exit 1
# for protection, pointer, input or output failure.
    .global _start
    .type   _start, @function
_start:
    lla     s1, guard
    lla     s2, result
    mv      a0, s1
    li      a1, REGION
    li      a2, 0
    li      a7, SYS_MPROTECT
    ecall
    bnez    a0, .Lbad
    .irp    n, 0, 0x100000000, -1
    li      a0, \n
    li      a1, 0
    li      a2, 0
    call    bin2bcdP_big
    bnez    a0, .Lbad
    .endr
.Lrecord:
    li      a0, STDIN
    mv      a1, s2
    li      a2, 8
    li      a7, SYS_READ
    ecall
    beqz    a0, .Lexit
    li      t6, 8
    bne     a0, t6, .Lbad
    ld      s3, 0(s2)
    beqz    s3, .Lbad
    li      t6, MAX_INPUT
    bgtu    s3, t6, .Lbad
    sub     s4, s1, s3
    li      a0, STDIN
    mv      a1, s4
    mv      a2, s3
    call    read_exact
    bnez    a0, .Lbad
    li      t0, '!'
    li      t1, 8
.Lfill:
    add     t2, s2, t1
    sb      t0, 0(t2)
    addi    t1, t1, 1
    li      t6, (8+SPAN)
    bltu    t1, t6, .Lfill
    mv      a0, s3
    mv      a1, s4
    addi    s5, s2, 17
    mv      a2, s5
    call    bin2bcdP_big
    bne     a2, s5, .Lbad
    bne     a1, s4, .Lbad
    sd      a0, 0(s2)
    li      a0, STDOUT
    mv      a1, s2
    li      a2, (8+SPAN)
    call    write_span
    bltz    a0, .Lbad
    li      a0, STDOUT
    mv      a1, s4
    mv      a2, s3
    call    write_span
    bgez    a0, .Lrecord
.Lbad:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
