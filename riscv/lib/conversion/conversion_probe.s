# =============================================================================
# Project:      asm-linux-maintenance
# File:         conversion_probe.s
# Description:  Call a fixed-width converter for each regular-file record.
# Memory Layout:
#   Header: method and output offset (two words), 32 input bytes.
#   Output: two 64-bit words and 128 guarded destination bytes.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .equ    SINGLE, 0
    .equ    PAIR, 1
    .equ    VECTOR, 2
    .equ    SIMD_PAIR, 3
    .equ    POINTER_PAIR, 4
    .equ    STORE, 5
    .equ    INDIRECT, 6
    .equ    BUFFERS, 7
    .equ    AT_HWCAP, 16
    .equ    RECORD, 192

    .section .rodata
    .balign 8
    .macro  entry name, mode
    .word   \name - methods, \mode
    .endm
methods:
    .include "methods.inc"
methods_end:

    .section .bss
    .balign 64
storage:
    .skip   RECORD

    .section .text
    .p2align 2
# Read complete records and return only the output area. Exit 1 for
# invalid input or I/O, 77 for a requested vector entry without V.
    .global _start
    .type   _start, @function
_start:
    ld      t0, 0(sp)
    addi    t1, sp, 16
    slli    t0, t0, 3
    add     t1, t1, t0
.Lenv:
    ld      t0, 0(t1)
    addi    t1, t1, 8
    bnez    t0, .Lenv
.Laux:
    ld      t0, 0(t1)
    ld      s2, 8(t1)
    addi    t1, t1, 16
    beqz    t0, .Lbad
    li      t6, AT_HWCAP
    bne     t0, t6, .Laux
    lla     s1, storage
    lla     s3, methods
    mv      s5, sp
.Lread:
    li      a0, STDIN
    mv      a1, s1
    li      a2, RECORD
    li      a7, SYS_READ
    ecall
    beqz    a0, .Lexit
    li      t6, RECORD
    bne     a0, t6, .Lbad
    ld      t0, 0(s1)
    ld      t1, 8(s1)
    lla     t6, methods_end
    sub     t6, t6, s3
    srli    t6, t6, 3
    bgeu    t0, t6, .Lbad
    li      t6, 32
    bgtu    t1, t6, .Lbad
    slli    t0, t0, 3
    add     t2, s3, t0
    lw      t3, 0(t2)
    add     t3, s3, t3
    lw      s4, 4(t2)
    ld      a0, 16(s1)
    ld      a1, 24(s1)
    li      t6, SIMD_PAIR
    bne     s4, t6, .Lmode
    srli    t5, s2, 21
    andi    t5, t5, 1
    beqz    t5, .Lunsupported
    li      s4, PAIR
.Lmode:
    addi    t4, s1, 64
    add     t4, t4, t1
    li      t6, POINTER_PAIR
    bne     s4, t6, .Lstore
    mv      a0, t4
    addi    a1, s1, 16
    li      s4, PAIR
    j       .Lcall
.Lstore:
    li      t6, INDIRECT
    bne     s4, t6, .Ldirect
    mv      a1, t4
    li      s4, STORE
    j       .Lcall
.Ldirect:
    li      t6, BUFFERS
    bne     s4, t6, .Lvalue
    addi    a0, s1, 17              # Deliberately unaligned source
    li      s4, STORE
.Lvalue:
    li      t6, STORE
    bne     s4, t6, .Lvector
    mv      a1, t4
    j       .Lcall
.Lvector:
    li      t6, VECTOR
    bne     s4, t6, .Lcall
    srli    t5, s2, 21
    andi    t5, t5, 1
    beqz    t5, .Lunsupported
    addi    a1, s1, 16
    mv      a0, t4
.Lcall:
    jalr    t3
    bne     sp, s5, .Lbad
    li      t6, VECTOR
    beq     s4, t6, .Lwrite
    li      t6, STORE
    beq     s4, t6, .Lwrite
    sd      a0, 48(s1)
    li      t6, PAIR
    bne     s4, t6, .Lwrite
    sd      a1, 56(s1)
.Lwrite:
    li      a0, STDOUT
    addi    a1, s1, 48
    li      a2, (RECORD-48)
    call    write_span
    li      t6, (RECORD-48)
    beq     a0, t6, .Lread
.Lbad:
    li      a0, 1
    j       .Lexit
.Lunsupported:
    li      a0, 77
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
