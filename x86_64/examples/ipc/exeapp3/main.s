# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Pass one explicit environment entry to a Bash script.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .rodata
filename:
    .asciz  "test.sh"
    .equ    filename_len, .-filename
variable:
    .asciz  "TESTVAR=123456"

    .macro  vectors
    pushq   $0
    leaq    variable(%rip), %rax
    pushq   %rax
    movq    %rsp, %rdx                  # envp contains exactly one string
    pushq   $0
    leaq    filename(%rip), %rax
    pushq   %rax
    movq    %rsp, %rsi
    .endm
    .include "../exec.inc"
