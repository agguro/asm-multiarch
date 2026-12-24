// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Pass three fixed-size messages through one anonymous pipe.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "../pipe.inc"
    .equ    width, 8
    .section .rodata
messages:
    .ascii  "hello #1hello #2hello #3"
error:
    .ascii  "pipe error"
    .equ    error_len, .-error

    .section .data
line:
    .skip   width
    .byte   10

    .section .text
    .p2align 2
// Linux entry. The three records fit in an empty pipe, allowing one
// process to finish writing before reading. Exit 1 on any I/O failure.
    .global _start
    .type   _start, %function
_start:
    open_pipe
    adr     x19, messages
    mov     w20, #3
.Lwrite:
    ldr     w0, writer
    mov     x1, x19
    mov     x2, #width
    bl      write_span
    tbnz    x0, #63, .Lbad
    add     x19, x19, #width
    subs    w20, w20, #1
    b.ne    .Lwrite
    close_end writer
    mov     w20, #3
.Lread:
    receive line, width
    cbnz    x0, .Lbad
    mov     w0, #STDOUT
    send    line, width+1
    tbnz    x0, #63, .Lbad
    subs    w20, w20, #1
    b.ne    .Lread
    close_end reader
    mov     w0, wzr
    b       .Lexit
.Lpipe_error:
    mov     w0, #2
    send    error, error_len
.Lbad:
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
