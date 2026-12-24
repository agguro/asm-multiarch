// =============================================================================
// Project:      asm-linux-maintenance
// File:         probe.s
// Description:  Report the raw library result on a separate descriptor.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .equ    SYS_CLOSE, 57
    .section .text
    .p2align 2
// Linux entry. An extra argument closes stdout after loader startup.
// Emit the signed result as eight bytes on stderr. Exit 1 on probe failure.
    .global _start
    .type   _start, %function
_start:
    ldr     x0, [sp]
    cmp     x0, #1
    b.eq    .Lcall
    mov     w0, #STDOUT
    mov     x8, #SYS_CLOSE
    svc     #0
    cbnz    x0, .Lbad
.Lcall:
    bl      writestring
    str     x0, [sp, #-16]!
    mov     w0, #2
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
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
