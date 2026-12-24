# =============================================================================
# Project:      asm-linux-maintenance
# File:         switchcase_zmm.s
# Description:
#   Toggle ASCII letter case in 64-byte blocks with scalar edges.
# Architecture: x86_64 | Linux SysV ABI | AVX-512F+BW | AT&T Syntax
# =============================================================================

    .section .text

# Function:     switchcase_zmm
# Input:        rdi = writable NUL-terminated bytes, any alignment.
# Output:       Return original pointer in rax.
# Clobbers:     rdi, rdx, zmm0-2, k1-k2 and arithmetic flags.
#   ASCII only, no error result. Only the prefix before NUL may change.
#   Vector paths need readable aligned blocks containing the terminator.
    .global switchcase_zmm
    .type   switchcase_zmm, @function
switchcase_zmm:
    .equ    FILTER, 3
    .equ    WIDTH, 64
    .include "macros/ascii_case.inc"
    .size   switchcase_zmm, .-switchcase_zmm
    .section .note.GNU-stack, "", @progbits
