// =============================================================================
// Project:      asm-linux-maintenance
// File:         probe.s
// Description:  Verify bubble_sort from a separate AAPCS64 caller.
// Memory Layout:
//   One 288-byte pipe packet holds two little-endian 64-bit words (count,
//   offset), then 272 bytes for canaries and up to 30 signed elements.
//   Return both counters in place of the input header.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .equ    PACKET, 288
    .equ    LIMIT, 30
    .section .bss
    .balign 16
packet:
    .skip   PACKET

    .section .text
    .p2align 2

// Process entry. Reject short pipe transfers, invalid input and changes to
// x19-x29 or SP with status 1. No vector registers are used by the sort.
    .global _start
    .type   _start, %function
_start:
    mov     x0, #STDIN
    adr     x1, packet
    mov     x2, #PACKET
    mov     x8, #SYS_READ
    svc     #0
    cmp     x0, #PACKET
    b.ne    .Lfail
    adr     x2, packet
    ldp     x1, x3, [x2]
    cmp     x1, #LIMIT
    b.hi    .Lfail
    cmp     x3, #8
    b.lo    .Lfail
    cmp     x3, #9
    b.hi    .Lfail
    add     x0, x2, #16
    add     x0, x0, x3
    cmp     x1, #0
    csel    x0, xzr, x0, eq

    mov     x29, sp
    .irp    reg, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28
    mov     x\reg, #\reg
    .endr
    bl      bubble_sort
    cmp     sp, x29
    b.ne    .Lfail
    .irp    reg, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28
    cmp     x\reg, #\reg
    b.ne    .Lfail
    .endr

    adr     x3, packet
    stp     x0, x1, [x3]
    mov     x0, #STDOUT
    mov     x1, x3
    mov     x2, #PACKET
    mov     x8, #SYS_WRITE
    svc     #0
    cmp     x0, #PACKET
    cset    x0, ne
    b       .Lexit
.Lfail:
    mov     x0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
