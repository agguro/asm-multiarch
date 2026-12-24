// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Print Gregorian Easter dates by the archive epact method.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .equ    first_year, 1583
    .equ    last_year, 3000

    .section .data
date:
    .ascii  "00/00/0000\n"
    .equ    date_size, .-date

    .section .text
    .p2align 2
// Linux entry. Print one DD/MM/YYYY line per year. Exit 1 on write error.
    .global _start
    .type   _start, %function
_start:
    mov     w19, #first_year
    adr     x20, date
.Lyear:
    mov     w0, w19
    bl      easter
    mov     w21, w1
    bl      pair
    strh    w0, [x20]
    mov     w0, w21
    bl      pair
    sturh   w0, [x20, #3]
    mov     w2, #100
    udiv    w0, w19, w2
    msub    w21, w0, w2, w19
    bl      pair
    strh    w0, [x20, #6]
    mov     w0, w21
    bl      pair
    strh    w0, [x20, #8]
    mov     w0, #STDOUT
    mov     x1, x20
    mov     x2, #date_size
    bl      write_span
    tbnz    x0, #63, .Lbad
    add     w19, w19, #1
    cmp     w19, #last_year
    b.ls    .Lyear
    mov     w0, wzr
    b       .Lexit
.Lbad:
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

// pair takes 0 through 99 in w0. Return ASCII tens in the low byte
// and units in the next byte of w0. Clobber w0-w2.
    .type   pair, %function
pair:
    mov     w1, #10
    udiv    w2, w0, w1
    msub    w0, w2, w1, w0
    orr     w0, w2, w0, lsl #8
    mov     w1, #0x3030
    add     w0, w0, w1
    ret
    .size   pair, .-pair

// easter takes Gregorian year A in w0, 1583 through 3000.
// Return day w0 and month w1. Clobber w0-w8 and NZCV.
    .type   easter, %function
easter:
    mov     w1, #19
    udiv    w2, w0, w1
    msub    w2, w2, w1, w0
    add     w2, w2, #1              // Golden number G = A mod 19 + 1
    mov     w1, #100
    udiv    w3, w0, w1
    add     w3, w3, #1              // Century C = floor(A/100) + 1
    add     w4, w3, w3, lsl #1
    lsr     w4, w4, #2
    sub     w4, w4, #12             // Solar X = floor(3C/4) - 12
    mov     w5, #5
    add     w5, w5, w3, lsl #3
    mov     w1, #25
    udiv    w5, w5, w1
    sub     w5, w5, #5              // Lunar Y = floor((8C+5)/25) - 5
    add     w6, w0, w0, lsl #2
    lsr     w6, w6, #2
    sub     w6, w6, #10
    sub     w6, w6, w4              // Sunday offset Z = floor(5A/4) - 10 - X
    mov     w1, #11
    madd    w7, w2, w1, w5
    add     w7, w7, #20
    sub     w7, w7, w4
    mov     w1, #30
    udiv    w8, w7, w1
    msub    w7, w8, w1, w7          // Epact (11G + 20 + Y - X) mod 30
    cmp     w7, #24
    b.eq    .Ladjust
    cmp     w7, #25
    b.ne    .Lmoon
    cmp     w2, #11
    b.ls    .Lmoon
.Ladjust:
    add     w7, w7, #1
.Lmoon:
    mov     w0, #44
    sub     w0, w0, w7
    cmp     w0, #21
    b.hs    .Lsunday
    add     w0, w0, #30             // Full moon on or after March 21
.Lsunday:
    add     w6, w6, w0
    mov     w1, #7
    udiv    w2, w6, w1
    msub    w6, w2, w1, w6
    add     w0, w0, #7
    sub     w0, w0, w6              // Always advance to the next Sunday
    mov     w1, #3
    cmp     w0, #31
    b.ls    .Ldone
    sub     w0, w0, #31
    add     w1, w1, #1
.Ldone:
    ret
    .size   easter, .-easter

    .section .note.GNU-stack,"",%progbits
