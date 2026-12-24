// =============================================================================
// Project:      asm-linux-maintenance
// File:         probe.s
// Description:  Check all CGI reader results in a single-owner process.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .equ    SYS_BRK, 214
    .section .text
    .p2align 2

// Process entry. Echo at most eight bytes. Return reader status or 4 for
// bad padding, metadata, short output or failure to restore the break.
    .global _start
    .type   _start, %function
_start:
    ldr     x0, [sp]
    add     x1, sp, #16
    add     x0, x1, x0, lsl #3
    mov     w1, #8
    mov     w2, #1
    bl      cgi_read_post
    cbnz    w0, .Lexit
    ldr     w4, [x1, x2]
    cbnz    w4, .Lerror
    ldrb    w4, [x3]
    sub     w4, w4, #'0'
    cmp     x4, x2
    b.ne    .Lerror
    mov     x0, #STDOUT
    mov     x8, #SYS_WRITE
    svc     #0
    cmp     x0, x2
    b.ne    .Lerror
    mov     x0, x1
    mov     x8, #SYS_BRK
    svc     #0
    cmp     x0, x1
    b.ne    .Lerror
    mov     w0, wzr
    b       .Lexit
.Lerror:
    mov     w0, #4
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
