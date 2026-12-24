# =============================================================================
# Project:      asm-linux-maintenance
# File:         controller.inc
# Description:  Local sequenced-packet transport for synthetic HCI exercises.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .rodata
controller:
    .short  1
    .asciz  "./controller.sock"
    .equ    controller_len, .-controller
error:
    .ascii  "controller fixture error\n"
    .equ    error_len, .-error

    .section .bss
packet:
    .skip   259                         # Three header bytes, 255 data, one overflow

    .section .text
    .global _start
    .type   _start, @function
_start:
    movl    $41, %eax
    movl    $1, %edi                    # AF_UNIX only
    movl    $5, %esi                    # SOCK_SEQPACKET
    xorl    %edx, %edx
    syscall
    testq   %rax, %rax
    js      .Lfail
    movl    %eax, %r12d
    movl    %eax, %edi
    leaq    controller(%rip), %rsi
    movl    $controller_len, %edx
    movl    $42, %eax
    syscall
    testq   %rax, %rax
    js      .Lfail
    dialogue
    movl    $3, %eax
    movl    %r12d, %edi
    syscall
    xorl    %edi, %edi
    jmp     .Lexit
.Lfail:
    movl    $2, %edi
    leaq    error(%rip), %rsi
    movl    $error_len, %edx
    call    write_span
    movl    $1, %edi
.Lexit:
    movl    $60, %eax
    syscall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
