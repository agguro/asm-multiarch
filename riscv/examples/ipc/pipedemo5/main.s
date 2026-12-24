# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Show both ends of a sentence transfer across fork.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================
# GNU General Public License version 3. Original 64-bit version 24 August 2014.
# Based on Beej's Guide to IPC, http://beej.us/guide/bgipc/output/html/multipage/pipes.html

    .include "../pipe.inc"

    .section .rodata
sentence:
    .ascii  "this is the test sentence"
sentence_end:
    .equ    width, 25
    .ifdef  quoted
writing:
    .ascii  " CHILD: writing to the pipe\n"
writing_end:
leaving:
    .ascii  " CHILD: exiting\n"
leaving_end:
reading:
    .ascii  "PARENT: reading from pipe\n"
reading_end:
pipe_error:
    .ascii  "Pipe error"
pipe_error_end:
fork_error:
    .ascii  "Fork error"
fork_error_end:
    .else
writing:
    .ascii  "Child - writing to pipe\n"
writing_end:
leaving:
    .ascii  "Child - exiting\n"
leaving_end:
reading:
    .ascii  "Parent - reading from pipe...\n"
reading_end:
pipe_error:
    .ascii  "pipe error"
pipe_error_end:
fork_error:
    .ascii  "fork error"
fork_error_end:
done:
    .ascii  "done.\n"
done_end:
    .endif
wait_error:
    .ascii  "wait error"
wait_error_end:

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
report_end:

    .section .text
    .p2align 2
# Linux entry. Retain any output error in s2 while draining the pipe
# and waiting for the writer. Return 1 if either process fails.
    .global _start
    .type   _start, @function
_start:
    open_pipe
    fork_pipe
    close_end writer
    li      a0, STDOUT
    send    reading
    srli    s2, a0, 63
    receive buffer, width
    bnez    a0, .Lincomplete
    li      a0, STDOUT
    send    report
    bgez    a0, .Lwait
.Lincomplete:
    li      s2, 1
.Lwait:
    close_end reader
    mv      a0, s1
    call    wait_child
    bltz    a0, .Lwait_error
    bnez    a1, .Lbad
    bnez    s2, .Lbad
    .ifndef quoted
    li      a0, STDOUT
    send    done
    bltz    a0, .Lbad
    .endif
    j       .Lok
.Lchild:
    close_end reader
    li      a0, STDOUT
    send    writing
    bltz    a0, .Lbad
    lw      a0, writer
    send    sentence
    bltz    a0, .Lbad
    close_end writer
    li      a0, STDOUT
    send    leaving
    bltz    a0, .Lbad
.Lok:
    mv      a0, zero
    j       .Lexit
.Lpipe_error:
    li      a0, 2
    send    pipe_error
    j       .Lbad
.Lfork_error:
    li      a0, 2
    send    fork_error
    j       .Lbad
.Lwait_error:
    li      a0, 2
    send    wait_error
.Lbad:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
