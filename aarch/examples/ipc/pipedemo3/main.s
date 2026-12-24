// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Display a parent message in plain or counted pipe reads.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "../pipe.inc"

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
    .p2align 2
// Linux entry. Send the entire paragraph and wait for the child's
// output before reporting completion. Return 1 on failure.
    .global _start
    .type   _start, %function
_start:
    open_pipe
    fork_pipe
    close_end reader
    ldr     w0, writer
    send    message, message_len
    mov     x20, x0
    close_end writer                // The child reads until EOF
    mov     x0, x19
    bl      wait_child
    tbnz    x0, #63, .Lfailed
    cbnz    w1, .Lfailed
    tbnz    x20, #63, .Lbad
    mov     w0, #STDOUT
    send    finished, finished_len
    tbnz    x0, #63, .Lbad
    b       .Lok
.Lchild:
    close_end writer
.Lread:
    ldr     w0, reader
    adr     x1, buffer
    mov     x2, #width
    mov     x8, #SYS_READ
    svc     #0
    cmn     x0, #EINTR
    b.eq    .Lread
    tbnz    x0, #63, .Lbad
    cbz     x0, .Lclose
    add     x3, x1, x0              // Use the actual length on the last row
    adr     x4, suffix
    mov     w5, #suffix_len
.Lappend:
    ldrb    w6, [x4], #1
    strb    w6, [x3], #1
    subs    w5, w5, #1
    b.ne    .Lappend
    adr     x1, line
    .ifdef  counted
    add     w0, w0, #'0'            // At most eight bytes
    strb    w0, [x1]
    .endif
    sub     x2, x3, x1
    mov     w0, #STDOUT
    bl      write_span
    tbnz    x0, #63, .Lbad
    b       .Lread
.Lclose:
    close_end reader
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
.Lfailed:
    mov     w0, #2
    send    failed, failed_len
.Lbad:
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
