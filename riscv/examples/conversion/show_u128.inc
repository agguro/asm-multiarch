# =============================================================================
# Project:      asm-linux-maintenance
# File:         show_u128.inc
# Description:  Show the sample or stream guarded test vectors to format_u128.
# Architecture: RISC-V 64 | Linux RV64GC LP64D little endian
# =============================================================================

    .include "linux.inc"
    .section .rodata
    .balign 8
sample:
    .quad   0x0123456789abcdef

    .section .bss
    .balign 16
words:
    .skip   16
guard:
    .skip   1
digits:
    .skip   DIGITS
newline:
    .skip   1

    .section .text
    .p2align 2

# Process entry without arguments. Display the original heading and digits.
# The probe consumes 16-byte little-endian pairs and returns guarded fields.
# Exit 1 for I/O or register mismatch. s1 retains the initial SP.
    .global _start
    .type   _start, @function
_start:
    .ifdef  PROBE
    mv      s1, sp
.Lread:
    li      a0, STDIN
    lla     a1, words
    li      a2, 16
    li      a7, SYS_READ
    ecall
    beqz    a0, .Lexit
    li      t6, 16
    bne     a0, t6, .Lfailed
    ld      a2, 8(a1)
    ld      a1, 0(a1)
    lla     a0, digits
    li      a3, '!'
    sb      a3, -1(a0)
    sb      a3, DIGITS(a0)
    li      a4, 4
    li      a5, 5
    li      a6, 6
    li      a7, 7
    li      t0, 9
    li      t1, 10
    li      t2, 11
    li      t3, 12
    call    format_u128
    bne     sp, s1, .Lfailed
    lla     t4, digits
    bne     a0, t4, .Lfailed
    lla     t4, words
    ld      t5, 0(t4)
    ld      t6, 8(t4)
    bne     a1, t5, .Lfailed
    bne     a2, t6, .Lfailed
    li      t6, '!'
    bne     a3, t6, .Lfailed
    .irp    reg, 4, 5, 6, 7
    li      t6, \reg
    bne     a\reg, t6, .Lfailed
    .endr
    .irp    reg, 0, 1, 2, 3
    li      t6, 9+\reg
    bne     t\reg, t6, .Lfailed
    .endr
    li      a0, STDOUT
    lla     a1, guard
    li      a2, DIGITS+2
    call    write_span
    bltz    a0, .Lfailed
    j       .Lread
    .else
    li      a0, STDOUT
    lla     a1, heading
    lla     a2, heading_end
    sub     a2, a2, a1
    call    write_span
    bltz    a0, .Lfailed
    lla     a0, digits
    lla     a1, sample
    ld      a1, 0(a1)
    mv      a2, a1
    call    format_u128
    mv      a1, a0
    li      a3, 10
    sb      a3, DIGITS(a1)
    li      a2, DIGITS+1
    .if     DIGITS != 128
.Ltrim:
    li      t6, 2
    beq     a2, t6, .Lprint
    lbu     a3, 0(a1)
    li      t6, '0'
    bne     a3, t6, .Lprint
    addi    a1, a1, 1
    addi    a2, a2, -1
    j       .Ltrim
    .endif
.Lprint:
    li      a0, STDOUT
    call    write_span
    srli    a0, a0, 63
    j       .Lexit
    .endif
.Lfailed:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
