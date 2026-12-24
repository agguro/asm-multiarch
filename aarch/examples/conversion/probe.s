// =============================================================================
// Project:      asm-linux-maintenance
// File:         probe.s
// Description:  Pass a stream of 64-bit inputs through the local conversion.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .section .text
    .p2align 2

// Process entry. Read whole words from a regular file. Return the result
// words on stdout. Exit 0 at EOF or 1 for I/O and alignment errors.
    .global _start
    .type   _start, %function
_start:
    sub     sp, sp, #16
    mov     x19, sp
.Lread:
    mov     x0, #STDIN
    mov     x1, sp
    mov     x2, #8
    mov     x8, #SYS_READ
    svc     #0
    cbz     x0, .Lexit
    cmp     x0, #8
    b.ne    .Lerror
    ldr     x0, [sp]
    bl      convert_word
    cmp     sp, x19
    b.ne    .Lerror
    str     x0, [sp]
    mov     x0, #STDOUT
    mov     x1, sp
    mov     x2, #8
    bl      write_span
    cmp     x0, #8
    b.eq    .Lread
.Lerror:
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
