# =============================================================================
# Project:      asm-linux-maintenance
# File:         toupper_xmm.s
# Description:
#   Uppercase ASCII letters in 16-byte blocks with scalar edges.
# Architecture: x86_64 | Linux SysV ABI | SSE2 | AT&T Syntax
# =============================================================================

    .section .text

# Function:     toupper_xmm
# Input:        rdi = writable NUL-terminated bytes, any alignment.
# Output:       Return original pointer in rax.
# Clobbers:     rdi, rdx, xmm0-2 and arithmetic flags.
#   ASCII only, no error result. Only the prefix before NUL may change.
#   Vector paths need readable aligned blocks containing the terminator.
    .global toupper_xmm
    .type   toupper_xmm, @function
toupper_xmm:
    .equ    FILTER, 1
    .equ    WIDTH, 16
    .include "macros/ascii_case.inc"
    .size   toupper_xmm, .-toupper_xmm
    .section .note.GNU-stack, "", @progbits
