// =============================================================================
// Project:      asm-linux-maintenance
// File:         probe.s
// Description:  Invoke the standalone signed fraction output modes.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .include "fraction.inc"
    .section .text
    .p2align 2
// Read three signed words from a regular file. Report one simplified
// fraction on stdout. Reject zero denominators and incomplete input.
    .global _start
    .type   _start, %function
_start:
    sub     sp, sp, #64
    mov     w0, #STDIN
    mov     x1, sp
    mov     x2, #24
    mov     x8, #SYS_READ
    svc     #0
    cmp     x0, #24
    b.ne    .Lbad
    ldp     x1, x2, [sp]
    ldr     w19, [sp, #16]
    adr     x0, coefficients
    invoke  load_method
    invoke  simplify_method
    mov     x1, sp
    mov     w2, w19
    invoke  write_method
    mov     x1, sp
    sub     x2, x0, x1
    mov     w0, #STDOUT
    bl      write_span
    tbnz    x0, #63, .Lbad
    mov     w0, wzr
    b       .Lexit
.Lbad:
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
