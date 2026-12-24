// =============================================================================
// Project:      asm-linux-maintenance
// File:         fixed.inc
// Description:  Write the enclosing example's complete constant CGI response.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .equ    RESPONSE_SIZE, .-response
    .size   response, RESPONSE_SIZE
    .include "linux.inc"
    .section .text
    .p2align 2

// Process entry without arguments. Keep all header and body bytes verbatim.
// Exit 0 after a full transfer or 1 for a returned write error.
    .global _start
    .type   _start, %function
_start:
    mov     x0, #STDOUT
    adr     x1, response
    mov     x2, #RESPONSE_SIZE
    bl      write_span
    lsr     x0, x0, #63
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
