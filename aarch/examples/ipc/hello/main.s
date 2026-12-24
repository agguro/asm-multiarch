// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Print the greeting for the first sibling execve demonstration.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .section .rodata
message:
    .ascii  "Hello world!\n"
    .equ    LENGTH, .-message

    .section .text
    .p2align 2
// Linux entry, no arguments or environment required. Drain the greeting
// through write_span. Exit 1 for a negative result, otherwise 0.
    .global _start
    .type   _start, %function
_start:
    mov     x0, #STDOUT
    adr     x1, message
    mov     x2, #LENGTH
    bl      write_span
    lsr     x0, x0, #63
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
