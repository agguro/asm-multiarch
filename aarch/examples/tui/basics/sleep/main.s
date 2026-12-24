// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Show a five-second Linux sleep between two terminal messages.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .equ    SECONDS, 5

    .section .rodata
before:
    .ascii  "sleeping for 5 seconds...\n"
    .equ    BEFORE_BYTES, .-before
after:
    .ascii  "back up and running.\n"
    .equ    AFTER_BYTES, .-after

    .section .text
    .p2align 2
// Linux entry without arguments. Exit 1 on write or sleep failure.
// An interruption must suppress the second message.
    .global _start
    .type   _start, %function
_start:
    mov     w0, #STDOUT
    adr     x1, before
    mov     x2, #BEFORE_BYTES
    bl      write_span
    tbnz    x0, #63, .Lbad
    mov     x0, #SECONDS
    bl      sleep
    cbnz    x0, .Lbad
    mov     w0, #STDOUT
    adr     x1, after
    mov     x2, #AFTER_BYTES
    bl      write_span
    lsr     x0, x0, #63
    b       .Lexit
.Lbad:
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
