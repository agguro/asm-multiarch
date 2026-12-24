# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Catch a deliberate integer divide fault and exit or retry.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    SIGFPE, 8
    .equ    FPE_INTDIV, 1
    .equ    SA_SIGINFO, 4
    .equ    SYS_exit, 60
    .equ    si_code, 8
    .equ    uc_rax, 144
    .equ    uc_rip, 168

    .section .rodata
division:
    .ascii  "Division by zero error\n"
    .equ    division_len, .-division
failure:
    .ascii  "sigaction error, terminating program.\n"
    .equ    failure_len, .-failure
    .ifdef  retry
normal:
    .ascii  "terminate program normally\n"
    .equ    normal_len, .-normal
    .endif

    .section .text
    .global _start
    .type   _start, @function
_start:
    movl    $SIGFPE, %edi
    leaq    handler(%rip), %rsi
    movl    $SA_SIGINFO, %edx
    call    install_signal
    testq   %rax, %rax
    js      .Lerror
    movl    $10, %ecx
.Lagain:
    movq    %rcx, %rax
    cqto
divide:
    idivq   %rax
    decq    %rcx
    jge     .Lagain                     # Deliberately include zero
    .ifdef  retry
    movl    $1, %edi
    leaq    normal(%rip), %rsi
    movl    $normal_len, %edx
    call    write_span
    testq   %rax, %rax
    js      .Lbad
    .endif
.Lok:
    xorl    %edi, %edi
    jmp     .Lexit
.Lerror:
    movl    $2, %edi
    leaq    failure(%rip), %rsi
    movl    $failure_len, %edx
    call    write_span
.Lbad:
    movl    $1, %edi
.Lexit:
    movl    $SYS_exit, %eax
    syscall
    .size   _start, .-_start

# Function:     handler
# Input:        edi = signal, rsi = siginfo, rdx = Linux AMD64 ucontext.
# Output:       Exit after reporting, or retry IDIV with saved RAX set to one.
# Clobbers:     Volatile registers restored by rt_sigreturn in retry mode.
    .type   handler, @function
handler:
    cmpl    $SIGFPE, %edi
    jne     .Lbad
    cmpl    $FPE_INTDIV, si_code(%rsi)
    jne     .Lbad
    leaq    divide(%rip), %rax
    cmpq    %rax, uc_rip(%rdx)
    jne     .Lbad
    cmpq    $0, uc_rax(%rdx)
    jne     .Lbad
    .ifdef  retry
    movq    $1, uc_rax(%rdx)            # CQO left the saved high dividend zero
    .endif
    subq    $8, %rsp
    movl    $2, %edi
    leaq    division(%rip), %rsi
    movl    $division_len, %edx
    call    write_span
    addq    $8, %rsp
    testq   %rax, %rax
    js      .Lbad
    .ifdef  retry
    ret
    .else
    jmp     .Lok
    .endif
    .size   handler, .-handler

    .section .note.GNU-stack,"",@progbits
