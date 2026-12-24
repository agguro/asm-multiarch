# =============================================================================
# Project:      asm-linux-maintenance
# File:         shuffle_probe.s
# Description:  Return guarded byte permutations for three shuffle algorithms.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .equ    LIMIT, 4096
    .equ    GUARDS, 10

    .section .bss
    .balign 8
header:
    .skip   16
storage:
    .skip   LIMIT + GUARDS

    .section .text
    .p2align 2
# Read selector, length and guarded bytes from a regular file. Exit 1
# on truncation or invalid fields. Exercise null zero-length calls first.
    .global _start
    .type   _start, @function
_start:
    .irp    name, fisher_yates_shuffle, sattolo_shuffle, merge_shuffle
    li      a0, 0
    li      a1, 0
    call    \name
    .endr
    lla     s1, storage
.Lheader:
    li      a0, STDIN
    lla     a1, header
    li      a2, 16
    li      a7, SYS_READ
    ecall
    beqz    a0, .Lexit
    li      t6, 16
    bne     a0, t6, .Lbad
    ld      s2, 0(a1)
    ld      s3, 8(a1)
    li      t6, 2
    bgtu    s2, t6, .Lbad
    li      t6, LIMIT
    bgtu    s3, t6, .Lbad
    li      a0, STDIN
    mv      a1, s1
    addi    a2, s3, GUARDS
    li      a7, SYS_READ
    ecall
    bne     a0, a2, .Lbad
    addi    a0, s1, 5
    mv      a1, s3
    beqz    s2, .Lfisher
    li      t6, 1
    beq     s2, t6, .Lsattolo
    call    merge_shuffle
    j       .Loutput
.Lfisher:
    call    fisher_yates_shuffle
    j       .Loutput
.Lsattolo:
    call    sattolo_shuffle
.Loutput:
    li      a0, STDOUT
    mv      a1, s1
    addi    a2, s3, GUARDS
    call    write_span
    bgez    a0, .Lheader
.Lbad:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
