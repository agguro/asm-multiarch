# =============================================================================
# Project:      asm-linux-maintenance
# File:         pipe.inc
# Description:  Create anonymous pipes and transfer fixed records.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    SYS_pipe, 22
    .equ    SYS_close, 3
    .equ    SYS_fork, 57
    .equ    SYS_exit, 60

    .section .bss
    .balign 4
reader:
    .skip   4
writer:
    .skip   4

    .macro  open_pipe
    leaq    reader(%rip), %rdi
    movl    $SYS_pipe, %eax
    syscall
    testq   %rax, %rax
    js      .Lpipe_error
    .endm

    .macro  close_end descriptor
    movl    \descriptor(%rip), %edi
    movl    $SYS_close, %eax
    syscall
    .endm

    .macro  send label, length
    leaq    \label(%rip), %rsi
    movl    $\length, %edx
    call    write_span
    testq   %rax, %rax
    .endm

    .macro  receive label, length
    movl    reader(%rip), %edi
    leaq    \label(%rip), %rsi
    movl    $\length, %edx
    call    read_exact
    testq   %rax, %rax
    .endm
