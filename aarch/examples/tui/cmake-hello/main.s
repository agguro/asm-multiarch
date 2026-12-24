// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Build a Linux PIE with CMake and direct binutils.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .section .rodata
message:
    .ascii  "Hello world\n"
    .equ    LENGTH, .-message

    .section .text
    .p2align 2
// Linux process entry without arguments. Exit with
// status 0 on complete output or 1 on error. Clobbers volatile registers.
    .global _start
    .type   _start, %function
_start:
    mov     x0, xzr
    add     x0, x0, #STDOUT         // Build the descriptor from zero
    adr     x1, message
    mov     x2, #LENGTH
    mov     x8, #SYS_WRITE
    svc     #0
    cmp     x0, #LENGTH
    cset    w0, ne
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
