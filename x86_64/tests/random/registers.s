# =============================================================================
# Project:      asm-linux-maintenance
# File:         registers.s
# Description:  Check callee-saved registers across both generator entry points.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text
    .global _start
    .type   _start, @function
_start:
    .irp    reg, rbx, rbp, r12, r13, r14, r15
    movabsq $0x1234567887654321, %\reg
    .endr
    movl    $42, %edi
    call    init_entropy
    call    get_random_number
    movabsq $0x1234567887654321, %rax
    movl    $1, %edi
    .irp    reg, rbx, rbp, r12, r13, r14, r15
    cmpq    %rax, %\reg
    jne     .Lexit
    .endr
    xorl    %edi, %edi
.Lexit:
    movl    $60, %eax
    syscall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
