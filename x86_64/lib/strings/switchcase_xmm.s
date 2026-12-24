# =============================================================================
# Project:      asm-linux-maintenance
# File:         switchcase_xmm.s
# Description:
#   Toggle ASCII letter case in 16-byte blocks with scalar edges.
# Architecture: x86_64 | Linux SysV ABI | SSE2 | AT&T Syntax
# =============================================================================

    .section .text

# Function:     switchcase_xmm
# Input:        rdi = writable NUL-terminated bytes, any alignment.
# Output:       Return original pointer in rax.
# Clobbers:     rdi, rdx, xmm0-2 and arithmetic flags.
#   ASCII only, no error result. Only the prefix before NUL may change.
#   Vector paths need readable aligned blocks containing the terminator.
    .global switchcase_xmm
    .type   switchcase_xmm, @function
switchcase_xmm:
    .equ    FILTER, 3
    .equ    WIDTH, 16
    .include "macros/ascii_case.inc"
    .size   switchcase_xmm, .-switchcase_xmm
    .section .note.GNU-stack, "", @progbits
