# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Demonstrate browser arguments and environment with a local probe.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .rodata
filename:
    .asciz  "browser-probe"
    .equ    filename_len, .-filename
command:
    .asciz  "firefox -new-tab"
site:
    .ifdef  subtree
    .asciz  "http://www.agguro.be"
    .else
    .asciz  "https://www.linuxnasm.be"
    .endif
display:
    .asciz  "DISPLAY=:0"
search:
    .asciz  "PATH=/usr/bin"

    .macro  vectors
    pushq   $0
    leaq    search(%rip), %rax
    pushq   %rax
    leaq    display(%rip), %rax
    pushq   %rax
    movq    %rsp, %rdx
    pushq   $0
    leaq    site(%rip), %rax
    pushq   %rax
    leaq    command(%rip), %rax         # Historical combined argv[0]
    pushq   %rax
    movq    %rsp, %rsi
    .endm
    .include "../exec.inc"
