# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Launch hello with either an empty or a named argument vector.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .rodata
filename:
    .asciz  "hello"
    .equ    filename_len, .-filename

    .macro  vectors
    pushq   $0
    movq    %rsp, %rdx                  # Empty environment
    pushq   $0
    .ifdef  named
    leaq    filename(%rip), %rax
    pushq   %rax                        # Subtree explicitly supplies argv[0]
    .endif
    movq    %rsp, %rsi
    .endm
    .include "../exec.inc"
