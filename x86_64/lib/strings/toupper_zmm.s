# =============================================================================
# Project:      asm-linux-maintenance
# File:         toupper_zmm.s
# Description:
#   Uppercase ASCII letters in 64-byte blocks with scalar edges.
# Architecture: x86_64 | Linux SysV ABI | AVX-512F+BW | AT&T Syntax
# =============================================================================

    .section .text

# Function:     toupper_zmm
# Input:        rdi = writable NUL-terminated bytes, any alignment.
# Output:       Return original pointer in rax.
# Clobbers:     rdi, rdx, zmm0-2, k1-k2 and arithmetic flags.
#   ASCII only, no error result. Only the prefix before NUL may change.
#   Vector paths need readable aligned blocks containing the terminator.
    .global toupper_zmm
    .type   toupper_zmm, @function
toupper_zmm:
    .equ    FILTER, 1
    .equ    WIDTH, 64
    .include "macros/ascii_case.inc"
    .size   toupper_zmm, .-toupper_zmm
    .section .note.GNU-stack, "", @progbits
