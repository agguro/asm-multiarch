# =============================================================================
# Project:      asm-linux-maintenance
# File:         histogram.inc
# Description:  Report 255 draws and nine one-byte frequency counters.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .equ    samples, 255
    .section .bss
table:
    .skip   9
report:
    .skip   1024                    # 510 bytes of draws and <=270 of counts
    .section .rodata
heading:
    .ascii  "number of generated "
heading_end:
separator:
    .ascii  "'s : "
separator_end:

    .section .text
    .p2align 2
    .macro  append text
    lla     a1, \text
    lla     a2, \text\()_end
    sub     a2, a2, a1
1:
    lbu     a3, 0(a1)
    addi    a1, a1, 1
    sb      a3, 0(s2)
    addi    s2, s2, 1
    addi    a2, a2, -1
    bne     a2, zero, 1b
    .endm
# No arguments. s1 is the one-based counter base and s2 advances
# through the report. One write_span call returns status via bit 63.
    .global _start
    .type   _start, @function
_start:
    call    initialize
    lla     s1, table-1
    lla     s2, report
    li      s3, samples
.Ldraw:
    li      a0, 1
    li      a1, 9
    call    generate_random
    add     t0, s1, a0
    lbu     a2, 0(t0)
    addi    a2, a2, 1
    sb      a2, 0(t0)
    ori     a0, a0, 48
    sb      a0, 0(s2)
    addi    s2, s2, 1
    addi    s3, s3, -1
    beq     s3, zero, .Lcounts
    li      a0, ','
    sb      a0, 0(s2)
    addi    s2, s2, 1
    j       .Ldraw
.Lcounts:
    li      a0, 10
    sb      a0, 0(s2)
    addi    s2, s2, 1
    li      s3, 1
.Lline:
    append  heading
    mv      a0, s3
    call    byte_decimal
    append  separator
    add     t0, s1, s3
    lbu     a0, 0(t0)
    call    byte_decimal
    li      a0, 10
    sb      a0, 0(s2)
    addi    s2, s2, 1
    addi    s3, s3, 1
    li      t6, 10
    bltu    s3, t6, .Lline
    lla     a1, report
    sub     a2, s2, a1
    li      a0, STDOUT
    call    write_span
    srli    a0, a0, 63
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

# Input a0 lower and a1 upper within 1–9. Return the inclusive
# sample in a0. A zero remainder selects the upper endpoint.
    .type   generate_random, @function
generate_random:
    addi    a0, a0, -1
    sub     a1, a1, a0
    addi    sp, sp, -32
    sd      a0, 0(sp)
    sd      a1, 8(sp)
    sd      ra, 16(sp)
    call    next_word
    ld      ra, 16(sp)
    ld      a1, 0(sp)
    ld      a2, 8(sp)
    addi    sp, sp, 32
    remu    a0, a0, a2
    bnez    a0, .Loffset
    mv      a0, a2
.Loffset:
    add     a0, a0, a1
    ret
    .size   generate_random, .-generate_random

# Private helper appends a0 (0–255) at s2. Pack each new digit at
# the high end, then rotate the most significant digit into view.
    .type   byte_decimal, @function
byte_decimal:
    li      a1, 10
    li      a2, 0
    li      a3, 0
.Lpack:
    divu    a4, a0, a1
    remu    a5, a0, a1
    ori     a5, a5, 48
    slli    a5, a5, 56
    srli    a2, a2, 8
    or      a2, a2, a5
    addi    a3, a3, 1
    mv      a0, a4
    bnez    a0, .Lpack
.Lemit:
    srli    a5, a2, 56
    slli    a2, a2, 8
    or      a2, a2, a5
    sb      a2, 0(s2)
    addi    s2, s2, 1
    addi    a3, a3, -1
    bne     a3, zero, .Lemit
    ret
    .size   byte_decimal, .-byte_decimal

    .section .note.GNU-stack,"",@progbits
