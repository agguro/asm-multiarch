// =============================================================================
// Project:      asm-linux-maintenance
// File:         archive.inc
// Description:  Return an acknowledgment on a second pipe after EOF.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================
// Historical source http://stackoverflow.com/questions/12649170/c-pipe-parent-to-read-from-child-before-child-ends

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
    .p2align 2
// Linux entry. Read to EOF and acknowledge the last byte only after
// printing the marker. Return 1 if either side fails.
    .global _start
    .type   _start, %function
_start:
    open_pipe
    adr     x0, ack_reader
    mov     x1, xzr
    mov     x8, #SYS_PIPE2
    svc     #0
    tbnz    x0, #63, .Lpipe_error
    fork_pipe
    close_end writer
    close_end ack_reader
    mov     w20, wzr
.Lread:
    receive buffer, 1
    tbnz    x0, #63, .Lfail
    cbnz    x0, .Leof
    mov     w0, #STDOUT
    send    buffer, 1
    tbz     x0, #63, .Lread
    mov     w20, #1                 // Drain even after output failure
    b       .Lread
.Leof:
    mov     w0, #STDOUT
    send    marker, marker_len
    tbnz    x0, #63, .Lfail
    ldr     w0, ack_writer
    send    buffer, 1
    tbz     x0, #63, .Ljoin
.Lfail:
    mov     w20, #1
.Ljoin:
    close_end reader
    close_end ack_writer            // Release child even without acknowledgment
    mov     x0, x19
    bl      wait_child
    tbnz    x0, #63, .Lbad
    cbnz    w1, .Lbad
    cbnz    w20, .Lbad
    b       .Lok
.Lchild:
    close_end reader
    close_end ack_writer
    adr     x19, message
    adr     x20, buffer
.Lbyte:
    ldrb    w1, [x19], #1
    cbz     w1, .Lack
    strb    w1, [x20]
    ldr     w0, writer
    send    buffer, 1
    tbnz    x0, #63, .Lbad
    b       .Lbyte
.Lack:
    close_end writer
    ldr     w0, ack_reader
    mov     x1, x20
    mov     x2, #1
    bl      read_exact
    cbnz    x0, .Lbad
    ldrb    w0, [x20]
    cmp     w0, #10
    b.ne    .Lbad
    b       .Lok
