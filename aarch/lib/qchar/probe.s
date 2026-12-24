// =============================================================================
// Project:      asm-linux-maintenance
// File:         probe.s
// Description:  Check unaligned reads, guard bytes and partial-register return.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .section .text
    .p2align 2
// Linux entry, no arguments. Return 1 on any mismatch, else 0.
// x19 tracks the expected code unit and x20 the unaligned address.
    .global _start
    .type   _start, %function
_start:
    sub     sp, sp, #16
    mov     w0, #0xa5
    strb    w0, [sp]
    mov     w0, #0x5a
    strb    w0, [sp, #3]
    mov     x19, xzr
    add     x20, sp, #1
.Lunit:
    strb    w19, [x20]
    lsr     w0, w19, #8
    strb    w0, [x20, #1]
    mov     x0, x20
    bl      getunicode
    cmp     x0, x19
    b.ne    .Lfailed
    ldrh    w1, [x20]
    cmp     w1, w19
    b.ne    .Lfailed
    ldrb    w1, [sp]
    cmp     w1, #0xa5
    b.ne    .Lfailed
    ldrb    w1, [sp, #3]
    cmp     w1, #0x5a
    b.ne    .Lfailed
    add     x19, x19, #1
    cmp     x19, #65536
    b.lo    .Lunit
    ldr     x0, =0x0123456789abcdef
    bl      setunicode
    ldr     x1, =0x0123456789ab0047
    cmp     x0, x1
    cset    w0, ne
    b       .Lexit
.Lfailed:
    mov     w0, #1
.Lexit:
    add     sp, sp, #16
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start
    .ltorg

    .section .note.GNU-stack,"",%progbits
