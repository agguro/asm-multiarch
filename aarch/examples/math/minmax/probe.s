// =============================================================================
// Project:      asm-linux-maintenance
// File:         probe.s
// Description:  Exercise the same scan object with synthetic lists.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .section .text
    .p2align 2
// Alternate entry. Read up to 32 bytes from a regular file. Report both
// signed results as 32-bit integers. Exit 1 on an I/O failure.
    .global probe
    .type   probe, %function
probe:
    sub     sp, sp, #32
    mov     w0, #STDIN
    mov     x1, sp
    mov     x2, #32
    mov     x8, #SYS_READ
    svc     #0
    tbnz    x0, #63, .Lbad
    mov     x1, x0
    mov     x0, sp
    bl      scan
    stp     w0, w1, [sp]
    mov     w0, #STDOUT
    mov     x1, sp
    mov     x2, #8
    mov     x8, #SYS_WRITE
    svc     #0
    cmp     x0, #8
    cset    w0, ne
    b       .Lexit
.Lbad:
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   probe, .-probe

    .section .note.GNU-stack,"",%progbits
