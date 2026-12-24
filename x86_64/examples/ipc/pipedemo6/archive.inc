# =============================================================================
# Project:      asm-linux-maintenance
# File:         archive.inc
# Description:  Return an acknowledgment on a second pipe after EOF.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================
# Historical source http://stackoverflow.com/questions/12649170/c-pipe-parent-to-read-from-child-before-child-ends

    .section .bss
ack_reader:
    .skip   4
ack_writer:
    .skip   4
buffer:
    .skip   1

    .section .rodata
message:
    .byte   10
    .ascii  "One of the fundamental features that makes Linux and other Unices useful is the 'pipe'.\n"
    .ascii  "Pipes allow separate processes to communicate without having been designed explicitly to work together.\n"
    .ascii  "This allows tools quite narrow in their function to be combined in complex ways.\n"
    .ascii  "In this example the child process reads this message and writes it into the write end of the first pipe, one by one.\n"
    .ascii  "The parent process will read the bytes from the read end of the first pipe and writes it to STDOUT, one by one.\n"
    .ascii  "When all bytes are read the parent informs the child that it can terminate by writing into the second pipe.\n"
    .byte   0
marker:
    .ascii  "\n--- end of data ---\n"
    .equ    marker_len, .-marker
pipe_error:
    .ascii  "pipe call error"
    .equ    pipe_len, .-pipe_error
fork_error:
    .ascii  "fork error"
    .equ    fork_len, .-fork_error

    .section .text
    .global _start
    .type   _start, @function
_start:
    open_pipe
    leaq    ack_reader(%rip), %rdi
    movl    $SYS_pipe, %eax
    syscall
    testq   %rax, %rax
    js      .Lpipe_error
    movl    $SYS_fork, %eax
    syscall
    testq   %rax, %rax
    js      .Lfork_error
    jz      .Lchild
    movq    %rax, %r12
    close_end writer
    close_end ack_reader
    xorl    %r13d, %r13d
.Lread:
    receive buffer, 1
    js      .Lfail
    jnz     .Leof
    movl    $1, %edi
    send    buffer, 1
    jns     .Lread
    movl    $1, %r13d                   # Drain even when stdout has failed
    jmp     .Lread
.Leof:
    movl    $1, %edi
    send    marker, marker_len
    js      .Lfail
    movl    ack_writer(%rip), %edi
    send    buffer, 1                   # Echo the final newline as acknowledgment
    jns     .Ljoin
.Lfail:
    movl    $1, %r13d
.Ljoin:
    close_end reader
    close_end ack_writer                # Release child even when output failed
    movq    %r12, %rdi
    call    wait_child
    testq   %rax, %rax
    js      .Lbad
    orl     %r13d, %edx
    jnz     .Lbad
    jmp     .Lok
.Lchild:
    close_end reader
    close_end ack_writer
    leaq    message(%rip), %r12
.Lbyte:
    movq    %r12, %rsi
    lodsb
    testb   %al, %al
    jz      .Lack
    movq    %rsi, %r12
    movb    %al, buffer(%rip)
    movl    writer(%rip), %edi
    send    buffer, 1
    js      .Lbad
    jmp     .Lbyte
.Lack:
    close_end writer
    movl    ack_reader(%rip), %edi
    leaq    buffer(%rip), %rsi
    movl    $1, %edx
    call    read_exact
    testq   %rax, %rax
    jnz     .Lbad
    cmpb    $10, buffer(%rip)
    jne     .Lbad
    jmp     .Lok
