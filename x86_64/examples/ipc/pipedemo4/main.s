# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Report pipe descriptors with writev or sequential writes.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================
# GNU General Public License version 3. Original 64-bit version 24 August 2014.
# Based on Beej's Guide to IPC, http://beej.us/guide/bgipc/output/html/multipage/pipes.html

    .include "../pipe.inc"
    .equ    SYS_writev, 20
    .section .rodata
sentence:
    .ascii  "this is the test sentence"
    .equ    width, .-sentence
error:
    .ascii  "pipe call error"
    .equ    error_len, .-error

    .section .data
writing:
    .ascii  "writing to file descriptor #"
    .equ    writing_len, .-writing
write_fd:
    .skip   21
reading:
    .ascii  "reading from file descriptor #"
    .equ    reading_len, .-reading
read_fd:
    .skip   21
quote:
    .ascii  "read \""
    .equ    quote_len, .-quote
buffer:
    .skip   width
ending:
    .ascii  "\"\n"
    .equ    ending_len, .-ending

    .ifndef separate
    .section .bss
    .balign 8
vectors:
    .skip   7*16

    .macro  vector label, length
    leaq    \label(%rip), %rax
    stosq
    movq    \length, %rax
    stosq
    addq    %rax, %rbx                  # Expected total for the single writev
    .endm
    .endif

    .section .text
    .global _start
    .type   _start, @function
_start:
    open_pipe
    movl    writer(%rip), %eax
    leaq    writing(%rip), %rsi
    movl    $writing_len, %edx
    call    decimal_line
    movq    %rdx, %r12
    .ifdef  separate
    movl    $1, %edi
    call    write_span
    testq   %rax, %rax
    js      .Lbad
    .endif
    movl    writer(%rip), %edi
    send    sentence, width
    js      .Lbad
    close_end writer
    movl    reader(%rip), %eax
    leaq    reading(%rip), %rsi
    movl    $reading_len, %edx
    call    decimal_line
    movq    %rdx, %r13
    .ifdef  separate
    movl    $1, %edi
    call    write_span
    testq   %rax, %rax
    js      .Lbad
    .endif
    receive buffer, width
    jnz     .Lbad
    close_end reader
    .ifdef  separate
    movl    $1, %edi
    send    quote, quote_len+width+ending_len
    js      .Lbad
    .else
    subq    $writing_len, %r12
    subq    $reading_len, %r13
    leaq    vectors(%rip), %rdi
    xorl    %ebx, %ebx
    vector  writing, $writing_len
    vector  write_fd, %r12
    vector  reading, $reading_len
    vector  read_fd, %r13
    vector  quote, $quote_len
    vector  buffer, $width
    vector  ending, $ending_len
.Lretry:
    movl    $1, %edi
    leaq    vectors(%rip), %rsi
    movl    $7, %edx
    movl    $SYS_writev, %eax
    syscall
    cmpq    $-4, %rax                   # EINTR before any data was transferred
    je      .Lretry
    cmpq    %rbx, %rax
    jne     .Lbad
    .endif
    xorl    %edi, %edi
    jmp     .Lexit
.Lpipe_error:
    movl    $2, %edi
    send    error, error_len
.Lbad:
    movl    $1, %edi
.Lexit:
    movl    $SYS_exit, %eax
    syscall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
