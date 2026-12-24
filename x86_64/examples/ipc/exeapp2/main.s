# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Pass hello and world to the argument inspection program.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .rodata
filename:
    .ifdef  staging
    .asciz  "./arguments"
    .else
    .asciz  "arguments"
    .endif
    .equ    filename_len, .-filename
first:
    .asciz  "hello"
second:
    .asciz  "world"

    .macro  vectors
    pushq   $0
    movq    %rsp, %rdx                  # Share argv terminator with empty envp
    leaq    second(%rip), %rax
    pushq   %rax
    leaq    first(%rip), %rax
    pushq   %rax
    leaq    filename(%rip), %rax
    pushq   %rax
    movq    %rsp, %rsi
    .endm
    .include "../exec.inc"
