// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Report pipe descriptors with writev or sequential writes.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================
// GNU General Public License version 3. Original 64-bit version 24 August 2014.
// Based on Beej's Guide to IPC, http://beej.us/guide/bgipc/output/html/multipage/pipes.html

    .include "../pipe.inc"
    .equ    SYS_WRITEV, 66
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
    adr     x3, \label
    mov     x4, \length
    stp     x3, x4, [x5], #16       // LP64 iovec base and byte count
    add     x21, x21, x4
    .endm
    .endif

    .section .text
    .p2align 2
// Linux entry. Retain the two formatted lengths in x19 and x20.
// Report the exact transfer on stdout, returning 1 on failure.
    .global _start
    .type   _start, %function
_start:
    open_pipe
    ldr     w0, writer
    adr     x1, writing
    mov     x2, #writing_len
    bl      decimal_line
    mov     x19, x2
    .ifdef  separate
    mov     w0, #STDOUT
    bl      write_span
    tbnz    x0, #63, .Lbad
    .endif
    ldr     w0, writer
    send    sentence, width
    tbnz    x0, #63, .Lbad
    close_end writer
    ldr     w0, reader
    adr     x1, reading
    mov     x2, #reading_len
    bl      decimal_line
    mov     x20, x2
    .ifdef  separate
    mov     w0, #STDOUT
    bl      write_span
    tbnz    x0, #63, .Lbad
    .endif
    receive buffer, width
    cbnz    x0, .Lbad
    close_end reader
    .ifdef  separate
    mov     w0, #STDOUT
    send    quote, quote_len+width+ending_len
    tbnz    x0, #63, .Lbad
    .else
    sub     x19, x19, #writing_len
    sub     x20, x20, #reading_len
    adr     x5, vectors
    mov     x21, xzr
    vector  writing, #writing_len
    vector  write_fd, x19
    vector  reading, #reading_len
    vector  read_fd, x20
    vector  quote, #quote_len
    vector  buffer, #width
    vector  ending, #ending_len
.Lretry:
    mov     w0, #STDOUT
    adr     x1, vectors
    mov     x2, #7
    mov     x8, #SYS_WRITEV
    svc     #0
    cmn     x0, #EINTR
    b.eq    .Lretry
    cmp     x0, x21                 // Reject any short vector write
    b.ne    .Lbad
    .endif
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
