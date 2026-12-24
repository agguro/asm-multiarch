// =============================================================================
// Project:      asm-linux-maintenance
// File:         static.s
// Source:       nasm-archive/examples/libraries/static/static.asm
// Description:  Write a fixed greeting with one Linux syscall.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .section .rodata
message:
    .ascii  "hello, you are in the static library\n"
    .equ    LENGTH, .-message

    .section .text
    .p2align 2
// writestring takes no arguments. Return the raw stdout write result
// in x0 including short counts or negative errno. Clobber x0-x2 and x8.
    .global writestring
    .type   writestring, %function
writestring:
    mov     w0, #STDOUT
    adr     x1, message
    mov     x2, #LENGTH
    mov     x8, #SYS_WRITE
    svc     #0
    ret
    .size   writestring, .-writestring

    .section .note.GNU-stack,"",%progbits
