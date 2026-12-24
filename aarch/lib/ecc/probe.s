// =============================================================================
// Project:      asm-linux-maintenance
// File:         probe.s
// Description:  Exercise all six ECC exports for a byte in every word lane.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .section .text
    .p2align 2
// Linux entry, no input. Emit six 32-bit results per case. The nested
// loops retain byte, shift, convention and shifted word in x19 through x22.
// Return 1 on write failure, otherwise 0.
    .global _start
    .type   _start, %function
_start:
    sub     sp, sp, #32
    mov     w19, wzr
.Lbyte:
    mov     w20, wzr
.Llane:
    lsl     x22, x19, x20
    mov     w21, wzr
.Lconvention:
    mov     x0, x22
    bl      parity
    str     w0, [sp]
    mov     x0, x22
    bl      parity64
    str     w0, [sp, #4]
    mov     w0, w19
    mov     w1, w21
    bl      checkparity
    str     w0, [sp, #8]
    mov     w0, w19
    mov     w1, w21
    bl      checkparitybit
    str     w0, [sp, #12]
    mov     x0, x22
    mov     w1, w21
    bl      checkparity63
    str     w0, [sp, #16]
    mov     w0, w19
    bl      hamming84
    str     w0, [sp, #20]
    mov     x0, #STDOUT
    mov     x1, sp
    mov     x2, #24
    bl      write_span
    cmp     x0, #24
    b.ne    .Lfailed
    eor     w21, w21, #1
    cbnz    w21, .Lconvention
    add     w20, w20, #8
    cmp     w20, #64
    b.lo    .Llane
    add     w19, w19, #1
    cmp     w19, #256
    b.lo    .Lbyte
    mov     x0, xzr
    b       .Lexit
.Lfailed:
    mov     x0, #1
.Lexit:
    add     sp, sp, #32
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
