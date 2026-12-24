# =============================================================================
# Project:      asm-linux-maintenance
# File:         switchcase_ymm.s
# Description:
#   Toggle ASCII letter case in 32-byte blocks with scalar edges.
# Architecture: x86_64 | Linux SysV ABI | AVX2 | AT&T Syntax
# =============================================================================

    .section .text

# Function:     switchcase_ymm
# Input:        rdi = writable NUL-terminated bytes, any alignment.
# Output:       Return original pointer in rax.
# Clobbers:     rdi, rdx, ymm0-2 and arithmetic flags.
#   ASCII only, no error result. Only the prefix before NUL may change.
#   Vector paths need readable aligned blocks containing the terminator.
    .global switchcase_ymm
    .type   switchcase_ymm, @function
switchcase_ymm:
    .equ    FILTER, 3
    .equ    WIDTH, 32
    .include "macros/ascii_case.inc"
    .size   switchcase_ymm, .-switchcase_ymm
    .section .note.GNU-stack, "", @progbits
