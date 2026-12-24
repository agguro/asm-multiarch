# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Evaluate three illustrative sine cycles for a YYYYMMDD argument.
#               Count Gregorian days to the current UTC date, then round each
#               binary64 result to an integer percentage.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .equ    SYS_GETTIMEOFDAY, 169
    .include "linux.inc"
    .equ    AT_HWCAP, 16
    .equ    STDERR, 2
    .equ    SECONDS_PER_DAY, 86400
    .equ    EPOCH_INDEX, 719468     # Days from 0000-03-01 to 1970-01-01
    .equ    LABEL_SIZE, 17

    .section .rodata
.Lusage:
    .ascii  "Usage: ./biorhythm YYYYMMDD\n"
.LUSAGE_end:
.Linvalid_text:
    .ascii  "Error: Invalid date format. Use YYYYMMDD.\n"
.LERROR_end:
.Lheading:
    .ascii  "--- Biorhythm Status for Today ---\n"
.LHEADING_end:
.Llabels:
    .ascii  "Physical Energy: "
    .ascii  "Emotional Mood:  "
    .ascii  "Intellectual:    "
    .balign 8
.Ltau:
    .double 6.283185307179586
.Lscale:
    .double 100.0
.Lperiods:
    .byte   23, 28, 33

    .section .bss
    .balign 8
timeval:
    .skip   16

    .section .text
    .p2align 2
# Linux initial argv. Require one YYYYMMDD argument. Return 1 on error,
# 77 if floating point is unavailable, or 0 after writing all three rows.
    .global _start
    .type   _start, @function
_start:
    ld      t0, 0(sp)
    li      t6, 2
    beq     t0, t6, .Lparse
    li      a0, STDOUT
    lla     a1, .Lusage
    lla     a2, .LUSAGE_end
    sub     a2, a2, a1
    call    write_span
    j       .Lfailure
.Lparse:
    ld      a1, 16(sp)
    li      a2, 4
    call    .Ldigits
    li      t6, 1
    blt     a0, t6, .Linvalid
    mv      s1, a0
    li      a2, 2
    call    .Ldigits
    beqz    a0, .Linvalid
    li      t6, 12
    bgtu    a0, t6, .Linvalid
    mv      s2, a0
    li      a2, 2
    call    .Ldigits
    li      t6, 1
    blt     a0, t6, .Linvalid
    lbu     t0, 0(a1)
    bnez    t0, .Linvalid
    mv      s3, a0
    mv      a0, s2
    call    daysinmonth
    li      t6, 2
    bne     s2, t6, .Lcheck
    mv      a0, s1
    call    is_leapyear
    addi    a0, a0, 28
.Lcheck:
    bgtu    s3, a0, .Linvalid
    mv      a0, s1
    mv      a1, s2
    mv      a2, s3
    call    .Lday_index
    mv      s1, a0

    lla     a0, timeval
    li      a1, 0
    li      a7, SYS_GETTIMEOFDAY
    ecall
    bnez    a0, .Lfailure
    lla     t0, timeval
    ld      t0, 0(t0)
    li      t1, SECONDS_PER_DAY
    div     t2, t0, t1
    rem     t0, t0, t1
    sltz    t3, t0
    sub     t2, t2, t3              # Floor negative partial UTC days
    li      t1, EPOCH_INDEX
    add     t2, t2, t1
    sub     s1, t2, s1
    bltz    s1, .Linvalid

    addi    t0, sp, 32              # envp after two arguments and NULL
.Lenv:
    ld      t1, 0(t0)
    addi    t0, t0, 8
    bnez    t1, .Lenv
.Laux:
    ld      t1, 0(t0)
    ld      t2, 8(t0)
    addi    t0, t0, 16
    beqz    t1, .Lunsupported
    li      t6, AT_HWCAP
    bne     t1, t6, .Laux
    andi    t2, t2, 8
    beqz    t2, .Lunsupported
    li      a0, STDOUT
    lla     a1, .Lheading
    lla     a2, .LHEADING_end
    sub     a2, a2, a1
    call    write_span
    bltz    a0, .Lfailure
    lla     s2, .Llabels
    lla     s3, .Lperiods
    li      s4, 3
.Lwave:
    li      a0, STDOUT
    mv      a1, s2
    li      a2, LABEL_SIZE
    call    write_span
    bltz    a0, .Lfailure
    mv      a0, s1
    lbu     a1, 0(s3)
    addi    s3, s3, 1
    call    .Lcycle
    call    .Lpercentage
    bltz    a0, .Lfailure
    addi    s2, s2, LABEL_SIZE
    addi    s4, s4, -1
    bne     s4, zero, .Lwave
    li      a0, 0
    j       .Lexit
.Lunsupported:
    li      a0, 77
    j       .Lexit
.Linvalid:
    li      a0, STDERR
    lla     a1, .Linvalid_text
    lla     a2, .LERROR_end
    sub     a2, a2, a1
    call    write_span
.Lfailure:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

# a1 string cursor, a2 digit count. Advance over each accepted byte.
# Return a0 numeric value or -1. Clobbers a2–a4 and t6.
    .type   .Ldigits, @function
.Ldigits:
    li      a0, 0
    li      a3, 10
.Ldigit:
    lbu     a4, 0(a1)
    addi    a4, a4, -'0'
    li      t6, 9
    bgtu    a4, t6, .Lbad_digit
    mul     t0, a0, a3
    add     a0, t0, a4
    addi    a1, a1, 1
    addi    a2, a2, -1
    bne     a2, zero, .Ldigit
    ret
.Lbad_digit:
    li      a0, -1
    ret
    .size   .Ldigits, .-.Ldigits

# Valid year a0, month a1, day a2 to March-based day index a0.
# Count leap days at the end of the year. Clobbers a1–a5 and t0.
    .type   .Lday_index, @function
.Lday_index:
    addi    a1, a1, -3
    bge     a1, zero, .Lmarch
    addi    a1, a1, 12
    addi    a0, a0, -1
.Lmarch:
    li      a3, 153
    li      a4, 2
    mul     t0, a1, a3
    add     a3, t0, a4
    li      a4, 5
    divu    a3, a3, a4              # Five-month blocks of 153 days
    addi    a2, a2, -1
    add     a3, a3, a2
    li      a4, 365
    mul     t0, a0, a4
    add     a3, t0, a3
    srli    t0, a0, 2
    add     a3, a3, t0
    li      a4, 100
    divu    a5, a0, a4
    sub     a3, a3, a5              # Exclude centuries, restore every fourth
    srli    t0, a5, 2
    add     a0, a3, t0
    ret
    .size   .Lday_index, .-.Lday_index

# a0 elapsed days, a1 period. Return signed a0 percentage. Reduce the
# phase before converting to double. Clobbers a2–a5, t0, t6, ft0–ft4, fflags.
    .type   .Lcycle, @function
.Lcycle:
    remu    a2, a0, a1
    slli    a3, a2, 1
    bleu    a3, a1, .Lcentered
    sub     a2, a2, a1              # Center the angle in [-pi, pi]
.Lcentered:
    fcvt.d.l ft0, a2
    fcvt.d.lu ft1, a1
    lla     t0, .Ltau
    fld     ft2, 0(t0)
    fmul.d  ft0, ft0, ft2
    fdiv.d  ft0, ft0, ft1
    fmul.d  ft1, ft0, ft0
    fneg.d  ft1, ft1
    fmv.d   ft2, ft0
    li      a3, 2
.Lterm:
# Each new term is the previous one times -x² / (k * (k+1)).
    addi    a4, a3, 1
    mul     a5, a3, a4
    fcvt.d.lu ft3, a5
    fmul.d  ft2, ft2, ft1
    fdiv.d  ft2, ft2, ft3
    fadd.d  ft0, ft0, ft2
    addi    a3, a3, 2
    li      t6, 26
    bltu    a3, t6, .Lterm
    lla     t0, .Lscale
    fld     ft4, 0(t0)
    fmul.d  ft0, ft0, ft4
    fcvt.w.d a0, ft0, rne            # Nearest integer with ties to even
    ret
    .size   .Lcycle, .-.Lcycle

# Print a0 in -100..100 with percent sign and LF. Return write_span
# status. The 16-byte scratch and saved frame keep SP aligned.
    .type   .Lpercentage, @function
.Lpercentage:
    addi    sp, sp, -32
    sd      ra, 8(sp)
    addi    a1, sp, 30
    li      t0, 0x0a25
    sh      t0, 0(a1)
    mv      a3, a0
    bgez    a0, .Lmagnitude
    neg     a3, a0
.Lmagnitude:
    li      a4, 10
.Ldecimal:
    divu    a5, a3, a4
    remu    a6, a3, a4
    addi    a6, a6, '0'
    addi    a1, a1, -1
    sb      a6, 0(a1)
    mv      a3, a5
    bnez    a3, .Ldecimal
    bgez    a0, .Lwrite
    li      a6, '-'
    addi    a1, a1, -1
    sb      a6, 0(a1)
.Lwrite:
    addi    a2, sp, 32
    sub     a2, a2, a1
    li      a0, STDOUT
    call    write_span
    ld      ra, 8(sp)
    addi    sp, sp, 32
    ret
    .size   .Lpercentage, .-.Lpercentage

    .section .note.GNU-stack,"",@progbits
