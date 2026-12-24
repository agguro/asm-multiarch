# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Send three numbered greetings from a child to its parent.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "../pipe.inc"

    .section .data
greeting:
    .ascii  "hello #1\n"
    .equ    width, .-greeting
    .equ    total, width*3
    .section .rodata
heading:
    .ascii  "Parent received: \n"
    .equ    heading_len, .-heading
pipe_error:
    .ascii  "pipe call error"
    .equ    pipe_len, .-pipe_error
fork_error:
    .ascii  "fork error"
    .equ    fork_len, .-fork_error

    .section .bss
buffer:
    .skip   total

    .section .text
    .global _start
    .type   _start, @function
_start:
    open_pipe
    movl    $SYS_fork, %eax
    syscall
    testq   %rax, %rax
    js      .Lfork_error
    jz      .Lchild
    movq    %rax, %r12
    close_end writer                    # Early child exit must produce EOF
    receive buffer, total
    movq    %rax, %r13
    close_end reader
    movq    %r12, %rdi
    call    wait_child
    testq   %rax, %rax
    js      .Lbad
    orq     %r13, %rdx
    jnz     .Lbad
    movl    $1, %edi
    send    heading, heading_len
    js      .Lbad
    movl    $1, %edi
    send    buffer, total
    js      .Lbad
    jmp     .Lok
.Lchild:
    close_end reader
    movl    $3, %ebx
.Lsend:
    movl    writer(%rip), %edi
    send    greeting, width
    js      .Lbad
    incb    greeting+width-2(%rip)      # Only the child's private copy changes
    decl    %ebx
    jnz     .Lsend
    close_end writer
.Lok:
    xorl    %edi, %edi
    jmp     .Lexit
.Lpipe_error:
    movl    $2, %edi
    send    pipe_error, pipe_len
    jmp     .Lbad
.Lfork_error:
    movl    $2, %edi
    send    fork_error, fork_len
.Lbad:
    movl    $1, %edi
.Lexit:
    movl    $SYS_exit, %eax
    syscall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
