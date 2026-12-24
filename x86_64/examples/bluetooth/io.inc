# =============================================================================
# Project:      asm-linux-maintenance
# File:         io.inc
# Description:  Send one fixture record or validate a bounded HCI event.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .macro  send_packet label, count
    movl    %r12d, %edi
    leaq    \label(%rip), %rsi
    movl    $\count, %edx
    call    write_span
    testq   %rax, %rax
    js      .Lfail
    .endm
    .macro  receive
    movl    %r12d, %edi
    leaq    packet(%rip), %rsi
    movl    $259, %edx
    xorl    %eax, %eax
    syscall
    cmpq    $3, %rax
    jl      .Lfail
    cmpb    $4, (%rsi)
    jne     .Lfail
    movzbl  2(%rsi), %edx
    addl    $3, %edx
    cmpl    %eax, %edx
    jne     .Lfail
    .endm
