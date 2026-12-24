# =============================================================================
# Project:      asm-linux-maintenance
# File:         probe.s
# Description:  Exercise register-only decimal output and process-local IPC.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .bss
buffer:
    .skip   32
seen:
    .byte   0
    .section .text
    .global _start
    .type   _start, @function
_start:
    movl    $10, %edi                   # SIGUSR1 to this process only
    leaq    handler(%rip), %rsi
    xorl    %edx, %edx
    call    install_signal
    testq   %rax, %rax
    js      .Lfail
    movl    $39, %eax
    syscall
    movl    %eax, %edi
    movl    $10, %esi
    movl    $62, %eax
    syscall
    cmpb    $1, seen(%rip)
    jne     .Lfail
    movl    $57, %eax
    syscall
    testq   %rax, %rax
    js      .Lfail
    jz      .Lchild
    movq    %rax, %r12
    movq    %rax, %rdi
    call    wait_child
    cmpq    %r12, %rax
    jne     .Lfail
    cmpl    $37<<8, %edx
    jne     .Lfail
    leaq    buffer(%rip), %rsi
    movb    $'=', (%rsi)
    movl    $1, %edx
    movl    $0xffffffff, %eax
    call    decimal_line
    movl    $1, %eax
    movl    $1, %edi
    syscall
    xorl    %edi, %edi
    jmp     .Lexit
.Lchild:
    movl    $37, %edi
    jmp     .Lexit
.Lfail:
    movl    $1, %edi
.Lexit:
    movl    $60, %eax
    syscall
    .size   _start, .-_start

# Interrupt the probe once and return through the helper's restorer.
    .type   handler, @function
handler:
    incb    seen(%rip)
    ret
    .size   handler, .-handler
    .section .note.GNU-stack,"",@progbits
