# =============================================================================
# Project:      asm-linux-maintenance
# File:         probe.s
# Description:  Verify the POST register results in a process that owns brk.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text
    .global _start
    .type   _start, @function
_start:
    movq    (%rsp), %rcx
    leaq    16(%rsp,%rcx,8), %rdi
    movl    $8, %esi
    movl    $1, %edx
    call    cgi_read_post
    movl    %eax, %edi
    testl   %eax, %eax
    jne     .Lexit
    movl    $4, %edi
    cmpl    $0, (%rsi,%rdx)
    jne     .Lexit
    movzbl  (%r8), %eax                 # Fixture lengths are single digits.
    subl    $48, %eax
    cmpq    %rdx, %rax
    jne     .Lexit
    movq    %rsi, %r12
    movl    $1, %edi
    movl    $1, %eax
    syscall
    movl    $4, %edi
    cmpq    %rdx, %rax
    jne     .Lexit
    movq    %r12, %rdi
    movl    $12, %eax
    syscall
    cmpq    %r12, %rax
    setne   %dil
    movzbl  %dil, %edi
.Lexit:
    movl    $60, %eax
    syscall
    .size   _start, .-_start
    .section .note.GNU-stack,"",@progbits
