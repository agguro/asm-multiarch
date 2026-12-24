# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Display a parent message in plain or counted pipe reads.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "../pipe.inc"
    .equ    SYS_read, 0
    .equ    EINTR, 4

    .section .rodata
message:
    .ascii  "One of the fundamental features that makes Linux and other Unices useful is the 'pipe'."
    .ascii  "Pipes allow separate processes to communicate without having been designed explicitly "
    .ascii  "to work together. This allows tools quite narrow in their function to be combined in complex ways."
    .equ    message_len, .-message
pipe_error:
    .ascii  "pipe error"
    .equ    pipe_len, .-pipe_error
fork_error:
    .ascii  "fork error"
    .equ    fork_len, .-fork_error
failed:
    .ascii  "Child failed\n"
    .equ    failed_len, .-failed
finished:
    .ascii  "Child finished\n"
    .ifndef counted
    .ascii  "\n"
    .endif
    .equ    finished_len, .-finished
suffix:
    .ifdef  counted
    .ascii  " | received by child"
    .equ    width, 8
    .else
    .equ    width, 40
    .endif
    .ascii  "\n"
    .equ    suffix_len, .-suffix

    .section .data
line:
    .ifdef  counted
    .ascii  "  chars | "
    .endif
    .equ    prefix_len, .-line
buffer:
    .skip   width+suffix_len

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
    close_end reader
    movl    writer(%rip), %edi
    send    message, message_len
    movq    %rax, %r13
    close_end writer                    # The child reads until EOF
    movq    %r12, %rdi
    call    wait_child
    testq   %rax, %rax
    js      .Lfailed
    testl   %edx, %edx
    jnz     .Lfailed
    testq   %r13, %r13
    js      .Lbad
    movl    $1, %edi
    send    finished, finished_len
    js      .Lbad
    jmp     .Lok
.Lchild:
    close_end writer
.Lread:
    movl    reader(%rip), %edi
    leaq    buffer(%rip), %rsi
    movl    $width, %edx
    movl    $SYS_read, %eax
    syscall
    cmpq    $-EINTR, %rax
    je      .Lread
    testq   %rax, %rax
    js      .Lbad
    jz      .Lclose
    leaq    (%rsi,%rax), %rdi           # Append directly after the bytes read
    leaq    suffix(%rip), %rsi
    movl    $suffix_len, %ecx
    rep movsb
    leaq    line(%rip), %rsi
    .ifdef  counted
    addb    $'0', %al                   # At most eight, always a single digit
    movb    %al, (%rsi)
    .endif
    movq    %rdi, %rdx
    subq    %rsi, %rdx
    movl    $1, %edi
    call    write_span
    testq   %rax, %rax
    js      .Lbad
    jmp     .Lread
.Lclose:
    close_end reader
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
    jmp     .Lbad
.Lfailed:
    movl    $2, %edi
    send    failed, failed_len
.Lbad:
    movl    $1, %edi
.Lexit:
    movl    $SYS_exit, %eax
    syscall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
