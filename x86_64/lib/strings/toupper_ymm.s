# =============================================================================
# Project:      asm-linux-maintenance
# File:         toupper_ymm.s
# Description:
#   Uppercase ASCII letters in 32-byte blocks with scalar edges.
# Architecture: x86_64 | Linux SysV ABI | AVX2 | AT&T Syntax
# =============================================================================

    .section .text

# Function:     toupper_ymm
# Input:        rdi = writable NUL-terminated bytes, any alignment.
# Output:       Return original pointer in rax.
# Clobbers:     rdi, rdx, ymm0-2 and arithmetic flags.
#   ASCII only, no error result. Only the prefix before NUL may change.
#   Vector paths need readable aligned blocks containing the terminator.
    .global toupper_ymm
    .type   toupper_ymm, @function
toupper_ymm:
    .equ    FILTER, 1
    .equ    WIDTH, 32
    .include "macros/ascii_case.inc"
    .size   toupper_ymm, .-toupper_ymm
    .section .note.GNU-stack, "", @progbits
