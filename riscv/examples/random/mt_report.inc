# =============================================================================
# Project:      asm-linux-maintenance
# File:         mt_report.inc
# Description:  Agguro (2013), timed Mersenne Twister output in ten columns.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# Source:       http://www.math.sci.hiroshima-u.ac.jp/~m-mat/MT/emt.html
# =============================================================================

    .equ    samples, 1000000
    .ifdef  wide
    .equ    width, 20
    .equ    word_bytes, 8
    .else
    .equ    width, 12
    .equ    word_bytes, 4
    .endif
    .equ    columns, 10

    .include "../../math/timed.inc"
title:
    .ifdef  wide
    .ascii  "Implementation of the 64 bits Mersenne Twister.\nby Agguro - Adapted\n"
    .else
    .ascii  "Implementation of the 32 bits Mersenne Twister.\nby Agguro - 2013\n"
    .endif
title_end:
elapsed:
    .ascii  "\nExecution time to generate and store 1000000 integers: "
elapsed_end:
suffix:
    .ascii  "s\n"
suffix_end:

    .section .bss
    .balign 8
state:
    .skip   word_bytes*state_size
index:
    .skip   8
row:
    .skip   (width+1)*columns
    .balign 8
values:
    .skip   word_bytes*samples      # Keep short-range labels before this array

    .section .text
    .p2align 2
# No arguments. Measure only generation and storage. s1 walks the
# sample array, s2 counts draws then rows and s3 advances within a
# row. Exit with status one for a clock or output failure.
    .global _start
    .type   _start, @function
_start:
    literal title
    .ifdef  fixture
    li      a0, 5489
    .else
    timestamp begin_time
    lla     t0, begin_time
    ld      a0, 0(t0)
    ld      a1, 8(t0)
    mul     a0, a0, a1              # Narrow Initialize consumes only the low word
    .endif
    call    Initialize
    timestamp begin_time
    lla     s1, values
    li      s2, samples
.Ldraw:
    call    ExtractNumber
    .ifdef  wide
    sd      a0, 0(s1)
    addi    s1, s1, 8
    .else
    sw      a0, 0(s1)
    addi    s1, s1, 4
    .endif
    addi    s2, s2, -1
    bne     s2, zero, .Ldraw
    timestamp end_time

    lla     s1, values
    li      s2, (samples/columns)
.Lrow:
    lla     s3, row
    li      s4, columns
.Lfield:
    .ifdef  wide
    ld      a0, 0(s1)
    addi    s1, s1, 8
    .else
    lw      a0, 0(s1)
    addi    s1, s1, 4
    .endif
    call    ConvertToDecimal
    li      a3, width
    sub     a3, a3, a2
    beq     a3, zero, .Lcopy
    li      a4, 32
.Lspace:
    sb      a4, 0(s3)
    addi    s3, s3, 1
    addi    a3, a3, -1
    bne     a3, zero, .Lspace
.Lcopy:
    lbu     a4, 0(a1)
    addi    a1, a1, 1
    sb      a4, 0(s3)
    addi    s3, s3, 1
    addi    a2, a2, -1
    bne     a2, zero, .Lcopy
    li      a4, ','
    sb      a4, 0(s3)
    addi    s3, s3, 1
    addi    s4, s4, -1
    bne     s4, zero, .Lfield
    li      a4, 10                  # Replace the last comma with LF
    sb      a4, -1(s3)
    lla     a1, row
    li      a2, ((width+1)*columns)
    output
    addi    s2, s2, -1
    bne     s2, zero, .Lrow
    literal elapsed
    duration
    literal suffix
    li      a0, 0
    j       .Lexit
.Lerror:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start
