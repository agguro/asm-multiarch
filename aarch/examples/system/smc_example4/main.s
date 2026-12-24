// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Author:       Based on the CasseroleBoi example credited in the subtree.
// Description:  Return from a fixed greeting through an explicit continuation.
// Architecture: AArch64 | Armv8-A Linux process entry
// =============================================================================

    .include "page.inc"
    .section .rodata
success:
    .ascii  "mprotect output value 0.\n"
    .equ    SUCCESS_LEN, .-success
failure:
    .ascii  "mprotect failure.\n"
    .equ    FAILURE_LEN, .-failure
message:
    .ascii  "copied code executed!\n"
    .equ    MESSAGE_LEN, .-message

    .section .text
    .p2align 2

// No inputs. Write the status and greeting on success. Use x19 as
// the continuation instead of LR. Exit one on a protection failure.
    .global _start
    .type   _start, %function
_start:
    adr     x20, page
    adr     x3, .Lgreeting
    ldp     x4, x5, [x3]
    stp     x4, x5, [x20]
    protect READ_EXEC
    mov     x0, #STDOUT
    adr     x1, success
    mov     x2, #SUCCESS_LEN
    mov     x8, #SYS_WRITE
    svc     #0
    adr     x19, .Lback
    adr     x1, message             // Resolve before changing PC.
    mov     x0, #STDOUT
    br      x20
.Lback:
    finish
.Lgreeting:
    mov     x2, #MESSAGE_LEN
    mov     x8, #SYS_WRITE
    svc     #0
    br      x19
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
