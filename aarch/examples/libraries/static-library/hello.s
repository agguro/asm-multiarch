// =============================================================================
// Project:      asm-linux-maintenance
// File:         hello.s
// Source:       x86_64/examples/tui/basics/static-library/hello.asm
// Description:  Resolve two callable assembly symbols from a static archive.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .section .rodata
message:
    .ascii  "Hello world!\n"
    .equ    LENGTH, .-message
    .section .text
    .p2align 2

// Process entry. Exit from the archive always succeeds, so handle
// a failed or short write with a separate status-one syscall.
    .global _start
    .type   _start, %function
_start:
    adr     x0, message
    mov     x1, #LENGTH
    bl      WriteString
    cmp     x0, #LENGTH
    b.eq    Exit
    mov     w0, #1
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
