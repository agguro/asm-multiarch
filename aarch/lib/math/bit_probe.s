// =============================================================================
// Project:      asm-linux-maintenance
// File:         bit_probe.s
// Description:  Return population, leading zeros both rotations and XOR shifts.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .section .text
    .p2align 2
// Read three little-endian words per regular-file record. Reuse the
// count as the population selector. Output five words or exit 1 on error.
    .global _start
    .type   _start, %function
_start:
    sub     sp, sp, #80
.Lread:
    mov     w0, #STDIN
    mov     x1, sp
    mov     x2, #24
    mov     x8, #SYS_READ
    svc     #0
    cbz     x0, .Lexit
    cmp     x0, #24
    b.ne    .Lerror
    ldr     x0, [sp]
    ldr     x1, [sp, #16]
    bl      popcount
    str     x0, [sp, #32]
    ldr     x0, [sp]
    bl      nlz
    str     x0, [sp, #40]
    ldp     x0, x1, [sp]
    ldr     x2, [sp, #16]
    bl      srol
    str     x0, [sp, #48]
    ldp     x0, x1, [sp]
    ldr     x2, [sp, #16]
    bl      sror
    str     x0, [sp, #56]
    ldr     x0, [sp]
    bl      xorshift_step
    str     x0, [sp, #64]
    mov     w0, #STDOUT
    add     x1, sp, #32
    mov     x2, #40
    bl      write_span
    cmp     x0, #40
    b.eq    .Lread
.Lerror:
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
