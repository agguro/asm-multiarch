// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Call print across object files.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .section .rodata
message:
    .ascii  "Hello world!\n"
    .equ    LENGTH, .-message

    .section .text
    .p2align 2
// Linux process entry without arguments. Exit with
// status 0 on complete output or 1 on error. Clobbers volatile registers.
    .global _start
    .type   _start, %function
_start:
    adr     x0, message
    mov     x1, #LENGTH
    bl      print
    cmp     x0, #LENGTH
    cset    w0, ne
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
