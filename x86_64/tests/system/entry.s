# =============================================================================
# Project:      asm-linux-maintenance
# File:         entry.s
# Description:  Verify the CRT-free stack adapter using a synthetic environment.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text
# Function:     main
# Input:        RDI argc, RSI argv, RDX envp. Arguments A and B, only K=V.
# Output:       EAX 37 for a valid call frame or 1 for a mismatch.
# Clobbers:     RAX, RCX, flags.
    .global main
    .type   main, @function
main:
    movl    $1, %eax
    movq    %rsp, %rcx
    andl    $15, %ecx
    cmpl    $8, %ecx
    jne     .Lreturn
    testq   %rbp, %rbp
    jne     .Lreturn
    cmpq    $3, %rdi
    jne     .Lreturn
    cmpq    $0, 24(%rsi)
    jne     .Lreturn
    movq    8(%rsi), %rcx
    cmpw    $65, (%rcx)
    jne     .Lreturn
    movq    16(%rsi), %rcx
    cmpw    $66, (%rcx)
    jne     .Lreturn
    leaq    32(%rsi), %rcx
    cmpq    %rcx, %rdx
    jne     .Lreturn
    cmpq    $0, 8(%rdx)
    jne     .Lreturn
    movq    (%rdx), %rcx
    cmpl    $0x00563d4b, (%rcx)          # K=V and its terminator
    jne     .Lreturn
    movl    $37, %eax
.Lreturn:
    ret
    .size   main, .-main
    .section .note.GNU-stack,"",@progbits
