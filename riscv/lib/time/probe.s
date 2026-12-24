# =============================================================================
# Project:      asm-linux-maintenance
# File:         probe.s
# Description:  Call a calendar function for each pair of 64-bit input words.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .section .rodata
    .balign 4
methods:
    .word   daysinmonth - methods
    .word   daysinmonth_legacy - methods
    .word   trimester - methods
    .word   quadrimester - methods
    .word   semester - methods
    .word   shiftedmonth - methods
    .word   easter_shifted_month - methods
    .word   is_weekend - methods
    .word   leapyear - methods
    .word   is_leapyear - methods
    .word   is_leapyear_bin - methods
    .word   is_leapyear_packedbcd - methods
    .word   is_leapyear_packedbcd_horner - methods
methods_end:
    .equ    CAPACITY, 16384

    .section .bss
    .balign 16
records:
    .skip   CAPACITY

    .section .text
    .p2align 2
# Read whole records from a regular file. Compact results in place as the
# output cursor advances half as fast. Invalid method or I/O error exits 1.
    .global _start
    .type   _start, @function
_start:
    lla     s1, records
    lla     s2, methods
.Lread:
    li      a0, STDIN
    mv      a1, s1
    li      a2, CAPACITY
    li      a7, SYS_READ
    ecall
    beqz    a0, .Lexit
    bltz    a0, .Lbad
    andi    t5, a0, 15
    bne     t5, zero, .Lbad
    add     s3, s1, a0
    mv      s4, s1
    mv      s5, s1
.Lcall:
    ld      t0, 0(s4)
    ld      a0, 8(s4)
    addi    s4, s4, 16
    lla     t6, methods_end
    sub     t6, t6, s2
    srli    t6, t6, 2
    bgeu    t0, t6, .Lbad
    slli    t0, t0, 2
    add     t0, t0, s2
    lw      t1, 0(t0)
    add     t1, s2, t1
    jalr    t1
    sd      a0, 0(s5)
    addi    s5, s5, 8
    bltu    s4, s3, .Lcall
    li      a0, STDOUT
    mv      a1, s1
    sub     a2, s5, s1
    call    write_span
    bgez    a0, .Lread
.Lbad:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
