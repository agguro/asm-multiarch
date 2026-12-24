// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Evaluate three illustrative sine cycles for a YYYYMMDD argument.
//               Count Gregorian days to the current UTC date, then round each
//               binary64 result to an integer percentage.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .equ    SYS_GETTIMEOFDAY, 169
    .include "linux.inc"
    .equ    AT_HWCAP, 16
    .equ    STDERR, 2
    .equ    SECONDS_PER_DAY, 86400
    .equ    EPOCH_INDEX, 719468         // Days from 0000-03-01 to 1970-01-01
    .equ    LABEL_SIZE, 17

    .section .rodata
.Lusage:
    .ascii  "Usage: ./biorhythm YYYYMMDD\n"
    .equ    USAGE_SIZE, .-.Lusage
.Linvalid_text:
    .ascii  "Error: Invalid date format. Use YYYYMMDD.\n"
    .equ    ERROR_SIZE, .-.Linvalid_text
.Lheading:
    .ascii  "--- Biorhythm Status for Today ---\n"
    .equ    HEADING_SIZE, .-.Lheading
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
// Linux initial argv. Require one YYYYMMDD argument. Return 1 on error,
// 77 if floating point is unavailable, or 0 after writing all three rows.
    .global _start
    .type   _start, %function
_start:
    ldr     x9, [sp]
    cmp     x9, #2
    b.eq    .Lparse
    mov     w0, #STDOUT
    adr     x1, .Lusage
    mov     x2, #USAGE_SIZE
    bl      write_span
    b       .Lfailure
.Lparse:
    ldr     x1, [sp, #16]
    mov     w2, #4
    bl      .Ldigits
    cmp     w0, #1
    b.lt    .Linvalid
    mov     w19, w0
    mov     w2, #2
    bl      .Ldigits
    cbz     w0, .Linvalid
    cmp     w0, #12
    b.hi    .Linvalid
    mov     w20, w0
    mov     w2, #2
    bl      .Ldigits
    cmp     w0, #1
    b.lt    .Linvalid
    ldrb    w9, [x1]
    cbnz    w9, .Linvalid
    mov     w21, w0
    mov     w0, w20
    bl      daysinmonth
    cmp     w20, #2
    b.ne    .Lcheck
    mov     w0, w19
    bl      is_leapyear
    add     w0, w0, #28
.Lcheck:
    cmp     w21, w0
    b.hi    .Linvalid
    mov     w0, w19
    mov     w1, w20
    mov     w2, w21
    bl      .Lday_index
    mov     x19, x0

    adr     x0, timeval
    mov     x1, #0
    mov     x8, #SYS_GETTIMEOFDAY
    svc     #0
    cbnz    x0, .Lfailure
    ldr     x9, timeval
    ldr     x10, =SECONDS_PER_DAY
    sdiv    x11, x9, x10
    msub    x9, x11, x10, x9
    cmp     x9, #0
    cset    x12, lt
    sub     x11, x11, x12           // Floor negative partial UTC days
    ldr     x10, =EPOCH_INDEX
    add     x11, x11, x10
    subs    x19, x11, x19
    b.mi    .Linvalid

    add     x9, sp, #32             // envp after two arguments and NULL
.Lenv:
    ldr     x10, [x9], #8
    cbnz    x10, .Lenv
.Laux:
    ldp     x10, x11, [x9], #16
    cbz     x10, .Lunsupported
    cmp     x10, #AT_HWCAP
    b.ne    .Laux
    tbz     x11, #0, .Lunsupported
    mov     w0, #STDOUT
    adr     x1, .Lheading
    mov     x2, #HEADING_SIZE
    bl      write_span
    tbnz    x0, #63, .Lfailure
    adr     x20, .Llabels
    adr     x21, .Lperiods
    mov     w22, #3
.Lwave:
    mov     w0, #STDOUT
    mov     x1, x20
    mov     x2, #LABEL_SIZE
    bl      write_span
    tbnz    x0, #63, .Lfailure
    mov     x0, x19
    ldrb    w1, [x21], #1
    bl      .Lcycle
    bl      .Lpercentage
    tbnz    x0, #63, .Lfailure
    add     x20, x20, #LABEL_SIZE
    subs    w22, w22, #1
    b.ne    .Lwave
    mov     w0, #0
    b       .Lexit
.Lunsupported:
    mov     w0, #77
    b       .Lexit
.Linvalid:
    mov     w0, #STDERR
    adr     x1, .Linvalid_text
    mov     x2, #ERROR_SIZE
    bl      write_span
.Lfailure:
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start
    .ltorg

// x1 string cursor, w2 digit count. Advance over each accepted byte.
// Return w0 numeric value or -1. Clobbers w2–w4 and NZCV.
    .type   .Ldigits, %function
.Ldigits:
    mov     w0, #0
    mov     w3, #10
.Ldigit:
    ldrb    w4, [x1]
    sub     w4, w4, #'0'
    cmp     w4, #9
    b.hi    .Lbad_digit
    madd    w0, w0, w3, w4
    add     x1, x1, #1
    subs    w2, w2, #1
    b.ne    .Ldigit
    ret
.Lbad_digit:
    mov     w0, #-1
    ret
    .size   .Ldigits, .-.Ldigits

// Valid year w0, month w1, day w2 to March-based day index w0.
// Count leap days at the end of the year. Clobbers w1–w5 and NZCV.
    .type   .Lday_index, %function
.Lday_index:
    subs    w1, w1, #3
    b.ge    .Lmarch
    add     w1, w1, #12
    sub     w0, w0, #1
.Lmarch:
    mov     w3, #153
    mov     w4, #2
    madd    w3, w1, w3, w4
    mov     w4, #5
    udiv    w3, w3, w4              // Five-month blocks of 153 days
    sub     w2, w2, #1
    add     w3, w3, w2
    mov     w4, #365
    madd    w3, w0, w4, w3
    add     w3, w3, w0, lsr #2
    mov     w4, #100
    udiv    w5, w0, w4
    sub     w3, w3, w5              // Exclude centuries, restore every fourth
    add     w0, w3, w5, lsr #2
    ret
    .size   .Lday_index, .-.Lday_index

// x0 elapsed days, x1 period. Return signed w0 percentage. Reduce the
// phase before converting to double. Clobbers x2–x5, v0–v4, FPSR and NZCV.
    .type   .Lcycle, %function
.Lcycle:
    udiv    x2, x0, x1
    msub    x2, x2, x1, x0
    sub     x3, x2, x1
    cmp     x1, x2, lsl #1
    csel    x2, x3, x2, lo          // Center the angle in [-pi, pi]
    scvtf   d0, x2
    ucvtf   d1, x1
    ldr     d2, .Ltau
    fmul    d0, d0, d2
    fdiv    d0, d0, d1
    fmul    d1, d0, d0
    fneg    d1, d1
    fmov    d2, d0
    mov     w3, #2
.Lterm:
    // Each new term is the previous one times -x² / (k * (k+1)).
    add     w4, w3, #1
    mul     w5, w3, w4
    ucvtf   d3, w5
    fmul    d2, d2, d1
    fdiv    d2, d2, d3
    fadd    d0, d0, d2
    add     w3, w3, #2
    cmp     w3, #26
    b.lo    .Lterm
    ldr     d4, .Lscale
    fmul    d0, d0, d4
    fcvtns  w0, d0                  // Nearest integer with ties to even
    ret
    .size   .Lcycle, .-.Lcycle

// Print w0 in -100..100 with percent sign and LF. Return write_span
// status. The 16-byte scratch and saved frame keep SP aligned.
    .type   .Lpercentage, %function
.Lpercentage:
    stp     x29, x30, [sp, #-32]!
    mov     x29, sp
    add     x1, sp, #30
    mov     w9, #0x0a25
    strh    w9, [x1]
    cmp     w0, #0
    cneg    w3, w0, lt
    mov     w4, #10
.Ldecimal:
    udiv    w5, w3, w4
    msub    w6, w5, w4, w3
    add     w6, w6, #'0'
    strb    w6, [x1, #-1]!
    mov     w3, w5
    cbnz    w3, .Ldecimal
    tbz     w0, #31, .Lwrite
    mov     w6, #'-'
    strb    w6, [x1, #-1]!
.Lwrite:
    add     x2, sp, #32
    sub     x2, x2, x1
    mov     w0, #STDOUT
    bl      write_span
    ldp     x29, x30, [sp], #32
    ret
    .size   .Lpercentage, .-.Lpercentage

    .section .note.GNU-stack,"",%progbits
