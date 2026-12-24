# =============================================================================
# Project:      asm-linux-maintenance
# File:         fixed.inc
# Description:  Write the enclosing example's complete constant CGI response.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

response_end:
    .equ    RESPONSE_SIZE, .-response
    .size   response, RESPONSE_SIZE
    .include "linux.inc"
    .section .text
    .p2align 2

# Process entry without arguments. Keep all header and body bytes verbatim.
# Exit 0 after a full transfer or 1 for a returned write error.
    .global _start
    .type   _start, @function
_start:
    li      a0, STDOUT
    lla     a1, response
    lla     a2, response_end
    sub     a2, a2, a1
    call    write_span
    srli    a0, a0, 63
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
