// =============================================================================
// Project:      asm-linux-maintenance
// File:         decimal_probe.s
// Description:  Return guarded decimal workspaces for complete 128-bit inputs.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .section .text
    .p2align 2
// Linux entry. Read a regular file, verify the returned span and
// emit 48 bytes including guards. Exit 1 for invalid spans or I/O.
    .global _start
    .type   _start, %function
_start:
    sub     sp, sp, #64
    add     x19, sp, #56
.Lnext:
    mov     w0, #STDIN
    mov     x1, sp
    mov     x2, #16
    mov     x8, #SYS_READ
    svc     #0
    cbz     x0, .Lexit
    cmp     x0, #16
    b.ne    .Lbad
    mov     x3, #-1
    stp     x3, x3, [sp, #16]
    stp     x3, x3, [sp, #32]
    stp     x3, x3, [sp, #48]
    ldp     x0, x1, [sp]
    mov     x2, x19
    bl      decimal128
    cbz     x1, .Lbad
    cmp     x1, #39
    b.hi    .Lbad
    add     x0, x0, x1
    cmp     x0, x19
    b.ne    .Lbad
    mov     w0, #STDOUT
    add     x1, sp, #16
    mov     x2, #48
    bl      write_span
    cmp     x0, #48
    b.eq    .Lnext
.Lbad:
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
