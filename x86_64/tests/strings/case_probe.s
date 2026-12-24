# =============================================================================
# Project:      asm-linux-maintenance
# File:         case_probe.s
# Description:
#   Check both the archive's register-preserving procedure convention
#   and the newer pointer-returning convention around one indirect call.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text
# Function:     case_probe
# Input:        rdi = writable string, rsi = entry point, edx = legacy boolean
# Output:       eax = 0 on success or 1 for a contract violation
# Clobbers:     volatile registers and flags; string modified by callee.
    .global case_probe
    .type   case_probe, @function
case_probe:
    pushq   %rbp
    pushq   %rbx
    pushq   %r12
    pushq   %r13
    pushq   %r14
    pushq   %r15
    pushq   %rdi                    # Seven saves align the call
    movq    %rsi, %r12
    movl    %edx, %r13d
    movl    $101, %ebx
    movl    $102, %ebp
    movl    $103, %r14d
    movl    $104, %r15d
    movl    $105, %eax
    movl    $106, %esi
    call    *%r12
    popq    %rcx
    pushfq
    popq    %rdx
    cld
    testl   $0x400, %edx
    jnz     .Lfail
    cmpq    $101, %rbx
    jne     .Lfail
    cmpq    $102, %rbp
    jne     .Lfail
    cmpq    $103, %r14
    jne     .Lfail
    cmpq    $104, %r15
    jne     .Lfail
    testl   %r13d, %r13d
    jz      .Lmodern
    cmpq    $105, %rax
    jne     .Lfail
    cmpq    $106, %rsi
    jne     .Lfail
    cmpq    %rcx, %rdi
    jne     .Lfail
    jmp     .Lpass
.Lmodern:
    cmpq    %rcx, %rax
    jne     .Lfail
.Lpass:
    xorl    %eax, %eax
    jmp     .Lrestore
.Lfail:
    movl    $1, %eax
.Lrestore:
    popq    %r15
    popq    %r14
    popq    %r13
    popq    %r12
    popq    %rbx
    popq    %rbp
    ret
    .size   case_probe, .-case_probe
    .section .note.GNU-stack, "", @progbits
