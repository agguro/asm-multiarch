# =============================================================================
# Project:      asm-linux-maintenance
# File:         tolower_ymm.s
# Description:
#   Lowercase ASCII letters in 32-byte blocks with scalar edges.
# Architecture: x86_64 | Linux SysV ABI | AVX2 | AT&T Syntax
# =============================================================================

    .section .text

# Function:     tolower_ymm
# Input:        rdi = writable NUL-terminated bytes, any alignment.
# Output:       Return original pointer in rax.
# Clobbers:     rdi, rdx, ymm0-2 and arithmetic flags.
#   ASCII only, no error result. Only the prefix before NUL may change.
#   Vector paths need readable aligned blocks containing the terminator.
    .global tolower_ymm
    .type   tolower_ymm, @function
tolower_ymm:
    .equ    FILTER, 2
    .equ    WIDTH, 32
    .include "macros/ascii_case.inc"
    .size   tolower_ymm, .-tolower_ymm
    .section .note.GNU-stack, "", @progbits
