// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Send three numbered greetings from a child to its parent.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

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
    .p2align 2
// Linux entry. The parent prints only a full transfer from a child
// that exited normally with status zero. Any failure exits 1.
    .global _start
    .type   _start, %function
_start:
    open_pipe
    fork_pipe
    close_end writer                // Allow EOF if the child exits early
    receive buffer, total
    mov     x20, x0
    close_end reader
    mov     x0, x19
    bl      wait_child
    tbnz    x0, #63, .Lbad
    cbnz    w1, .Lbad
    cbnz    x20, .Lbad
    mov     w0, #STDOUT
    send    heading, heading_len
    tbnz    x0, #63, .Lbad
    mov     w0, #STDOUT
    send    buffer, total
    tbnz    x0, #63, .Lbad
    b       .Lok
.Lchild:
    close_end reader
    mov     w20, #3
    adr     x21, greeting+width-2
.Lsend:
    ldr     w0, writer
    send    greeting, width
    tbnz    x0, #63, .Lbad
    ldrb    w1, [x21]
    add     w1, w1, #1
    strb    w1, [x21]               // Only the child modifies its copy
    subs    w20, w20, #1
    b.ne    .Lsend
    close_end writer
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
.Lbad:
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
