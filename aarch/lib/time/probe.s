// =============================================================================
// Project:      asm-linux-maintenance
// File:         probe.s
// Description:  Call a calendar function for each pair of 64-bit input words.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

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
    .equ    METHOD_COUNT, (. - methods) / 4
    .equ    CAPACITY, 16384

    .section .bss
    .balign 16
records:
    .skip   CAPACITY

    .section .text
    .p2align 2
// Read whole records from a regular file. Compact results in place as the
// output cursor advances half as fast. Invalid method or I/O error exits 1.
    .global _start
    .type   _start, %function
_start:
    adr     x19, records
    adr     x20, methods
.Lread:
    mov     w0, #STDIN
    mov     x1, x19
    mov     x2, #CAPACITY
    mov     x8, #SYS_READ
    svc     #0
    cbz     x0, .Lexit
    tbnz    x0, #63, .Lbad
    tst     x0, #15
    b.ne    .Lbad
    add     x21, x19, x0
    mov     x22, x19
    mov     x23, x19
.Lcall:
    ldp     x9, x0, [x22], #16
    cmp     x9, #METHOD_COUNT
    b.hs    .Lbad
    ldrsw   x10, [x20, x9, lsl #2]
    add     x10, x20, x10
    blr     x10
    str     x0, [x23], #8
    cmp     x22, x21
    b.lo    .Lcall
    mov     w0, #STDOUT
    mov     x1, x19
    sub     x2, x23, x19
    bl      write_span
    tbz     x0, #63, .Lread
.Lbad:
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
