// =============================================================================
// Project:      asm-linux-maintenance
// File:         libhello.s
// Source:       x86_64/examples/tui/basics/static-library/libhello.asm
// Description:  Two raw Linux syscall wrappers for the archive example.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .section .text
    .p2align 2

// WriteString takes readable bytes x0 and count x1. Return the raw
// result of one stdout write in x0. Clobber x0-x2 and x8.
    .global WriteString
    .type   WriteString, %function
WriteString:
    mov     x2, x1
    mov     x1, x0
    mov     w0, #STDOUT
    mov     x8, #SYS_WRITE
    svc     #0
    ret
    .size   WriteString, .-WriteString

// Exit takes no arguments and ends the calling thread with status zero.
    .global Exit
    .type   Exit, %function
Exit:
    mov     w0, wzr
    mov     x8, #SYS_EXIT
    svc     #0
    .size   Exit, .-Exit

    .section .note.GNU-stack,"",%progbits
