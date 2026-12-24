// =============================================================================
// Project:      asm-linux-maintenance
// File:         format_test.s
// Description:  Exercise unsigned formatters with guarded, unaligned buffers.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .section .text
    .p2align 2

// Read pairs of 64-bit values and capacities from a regular file. Report
// status, offset, length and 24 or 72 guarded bytes. Exit 1 on invalid I/O.
    .global _start
    .type   _start, %function
_start:
    ldr     x20, [sp]               // Extra argument selects hexadecimal
    sub     sp, sp, #96
    add     x19, sp, #25
.Lnext:
    mov     x0, #STDIN
    mov     x1, sp
    mov     x2, #16
    mov     x8, #SYS_READ
    svc     #0
    cbz     x0, .Lexit
    cmp     x0, #16
    b.ne    .Lfail
    ldp     x0, x2, [sp]
    cmp     x20, #3
    b.eq    .Lbinary
    cmp     x2, #22
    b.hi    .Lfail
    mov     x1, x19
    mov     x3, #-1
    stp     x3, x3, [sp, #24]
    str     x3, [sp, #40]
    cmp     x20, #1
    b.ne    .Lhex
    bl      u64toa
    b       .Lresult
.Lhex:
    bl      u64tohex
.Lresult:
    mov     x21, #48
.Loutput:
    sub     x1, x1, x19
    stp     x0, x1, [sp]
    str     x2, [sp, #16]
    mov     x0, #STDOUT
    mov     x1, sp
    mov     x2, x21
    bl      write_span
    cmp     x0, x21
    b.eq    .Lnext
.Lbinary:
    mov     x21, #96
    mov     x3, #-1
    stp     x3, x3, [sp, #24]
    stp     x3, x3, [sp, #40]
    stp     x3, x3, [sp, #56]
    stp     x3, x3, [sp, #72]
    str     x3, [sp, #88]
    mov     x1, x19
    bl      u64tobin
    cmp     x1, x19
    b.ne    .Lfail
    cmp     x0, #0
    csel    x1, x0, x19, ne         // Report zero offset for NULL
    cset    x0, eq
    b       .Loutput
.Lfail:
    mov     x0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
