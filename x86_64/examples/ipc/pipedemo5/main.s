# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Show both ends of a sentence transfer across fork.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================
# GNU General Public License version 3. Original 64-bit version 24 August 2014.
# Based on Beej's Guide to IPC, http://beej.us/guide/bgipc/output/html/multipage/pipes.html

    .include "../pipe.inc"

    .section .rodata
sentence:
    .ascii  "this is the test sentence"
    .equ    width, .-sentence
    .ifdef  quoted
writing:
    .ascii  " CHILD: writing to the pipe\n"
    .equ    writing_len, .-writing
leaving:
    .ascii  " CHILD: exiting\n"
    .equ    leaving_len, .-leaving
reading:
    .ascii  "PARENT: reading from pipe\n"
    .equ    reading_len, .-reading
pipe_error:
    .ascii  "Pipe error"
    .equ    pipe_len, .-pipe_error
fork_error:
    .ascii  "Fork error"
    .equ    fork_len, .-fork_error
    .else
writing:
    .ascii  "Child - writing to pipe\n"
    .equ    writing_len, .-writing
leaving:
    .ascii  "Child - exiting\n"
    .equ    leaving_len, .-leaving
reading:
    .ascii  "Parent - reading from pipe...\n"
    .equ    reading_len, .-reading
pipe_error:
    .ascii  "pipe error"
    .equ    pipe_len, .-pipe_error
fork_error:
    .ascii  "fork error"
    .equ    fork_len, .-fork_error
done:
    .ascii  "done.\n"
    .equ    done_len, .-done
    .endif
wait_error:
    .ascii  "wait error"
    .equ    wait_len, .-wait_error

    .section .data
report:
    .ifdef  quoted
    .ascii  "PARENT: read \""
    .else
    .ascii  "Parent - reads: "
    .endif
buffer:
    .skip   width
    .ifdef  quoted
    .ascii  "\"\n"
    .else
    .ascii  "\nwaiting for child\n"
    .endif
    .equ    report_len, .-report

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
    close_end writer
    movl    $1, %edi
    send    reading, reading_len
    sets    %r13b
    receive buffer, width
    jnz     .Lincomplete
    movl    $1, %edi
    send    report, report_len          # Keep the received line together
    jns     .Lwait
.Lincomplete:
    movb    $1, %r13b
.Lwait:
    close_end reader
    movq    %r12, %rdi
    call    wait_child
    testq   %rax, %rax
    js      .Lwait_error
    testl   %edx, %edx
    jnz     .Lbad
    testb   %r13b, %r13b
    jnz     .Lbad
    .ifndef quoted
    movl    $1, %edi
    send    done, done_len
    js      .Lbad
    .endif
    jmp     .Lok
.Lchild:
    close_end reader
    movl    $1, %edi
    send    writing, writing_len
    js      .Lbad
    movl    writer(%rip), %edi
    send    sentence, width
    js      .Lbad
    close_end writer
    movl    $1, %edi
    send    leaving, leaving_len
    js      .Lbad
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
.Lwait_error:
    movl    $2, %edi
    send    wait_error, wait_len
.Lbad:
    movl    $1, %edi
.Lexit:
    movl    $SYS_exit, %eax
    syscall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
