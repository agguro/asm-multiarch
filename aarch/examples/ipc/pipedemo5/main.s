// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Show both ends of a sentence transfer across fork.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================
// GNU General Public License version 3. Original 64-bit version 24 August 2014.
// Based on Beej's Guide to IPC, http://beej.us/guide/bgipc/output/html/multipage/pipes.html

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
    .p2align 2
// Linux entry. Retain any output error in w20 while draining the pipe
// and waiting for the writer. Return 1 if either process fails.
    .global _start
    .type   _start, %function
_start:
    open_pipe
    fork_pipe
    close_end writer
    mov     w0, #STDOUT
    send    reading, reading_len
    lsr     x20, x0, #63
    receive buffer, width
    cbnz    x0, .Lincomplete
    mov     w0, #STDOUT
    send    report, report_len
    tbz     x0, #63, .Lwait
.Lincomplete:
    mov     w20, #1
.Lwait:
    close_end reader
    mov     x0, x19
    bl      wait_child
    tbnz    x0, #63, .Lwait_error
    cbnz    w1, .Lbad
    cbnz    w20, .Lbad
    .ifndef quoted
    mov     w0, #STDOUT
    send    done, done_len
    tbnz    x0, #63, .Lbad
    .endif
    b       .Lok
.Lchild:
    close_end reader
    mov     w0, #STDOUT
    send    writing, writing_len
    tbnz    x0, #63, .Lbad
    ldr     w0, writer
    send    sentence, width
    tbnz    x0, #63, .Lbad
    close_end writer
    mov     w0, #STDOUT
    send    leaving, leaving_len
    tbnz    x0, #63, .Lbad
.Lok:
    mov     w0, wzr
    b       .Lexit
.Lpipe_error:
    mov     w0, #2
    send    pipe_error, pipe_len
    b       .Lbad
.Lfork_error:
    mov     w0, #2
    send    fork_error, fork_len
    b       .Lbad
.Lwait_error:
    mov     w0, #2
    send    wait_error, wait_len
.Lbad:
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
