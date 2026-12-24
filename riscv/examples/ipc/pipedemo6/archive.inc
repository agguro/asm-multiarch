# =============================================================================
# Project:      asm-linux-maintenance
# File:         archive.inc
# Description:  Return an acknowledgment on a second pipe after EOF.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================
# Historical source http://stackoverflow.com/questions/12649170/c-pipe-parent-to-read-from-child-before-child-ends

    .section .bss
ack_reader:
    .skip   4
ack_writer:
    .skip   4
buffer:
    .skip   1
buffer_end:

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
marker_end:
pipe_error:
    .ascii  "pipe call error"
pipe_error_end:
fork_error:
    .ascii  "fork error"
fork_error_end:

    .section .text
    .p2align 2
# Linux entry. Read to EOF and acknowledge the last byte only after
# printing the marker. Return 1 if either side fails.
    .global _start
    .type   _start, @function
_start:
    open_pipe
    lla     a0, ack_reader
    mv      a1, zero
    li      a7, SYS_PIPE2
    ecall
    bltz    a0, .Lpipe_error
    fork_pipe
    close_end writer
    close_end ack_reader
    mv      s2, zero
.Lread:
    receive buffer, 1
    bltz    a0, .Lfail
    bnez    a0, .Leof
    li      a0, STDOUT
    send    buffer
    bgez    a0, .Lread
    li      s2, 1                   # Drain even after output failure
    j       .Lread
.Leof:
    li      a0, STDOUT
    send    marker
    bltz    a0, .Lfail
    lw      a0, ack_writer
    send    buffer
    bgez    a0, .Ljoin
.Lfail:
    li      s2, 1
.Ljoin:
    close_end reader
    close_end ack_writer            # Release child even without acknowledgment
    mv      a0, s1
    call    wait_child
    bltz    a0, .Lbad
    bnez    a1, .Lbad
    bnez    s2, .Lbad
    j       .Lok
.Lchild:
    close_end reader
    close_end ack_writer
    lla     s1, message
    lla     s2, buffer
.Lbyte:
    lbu     a1, 0(s1)
    addi    s1, s1, 1
    beqz    a1, .Lack
    sb      a1, 0(s2)
    lw      a0, writer
    send    buffer
    bltz    a0, .Lbad
    j       .Lbyte
.Lack:
    close_end writer
    lw      a0, ack_reader
    mv      a1, s2
    li      a2, 1
    call    read_exact
    bnez    a0, .Lbad
    lbu     a0, 0(s2)
    li      t6, 10
    bne     a0, t6, .Lbad
    j       .Lok
