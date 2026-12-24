# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Report pipe descriptors with writev or sequential writes.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================
# GNU General Public License version 3. Original 64-bit version 24 August 2014.
# Based on Beej's Guide to IPC, http://beej.us/guide/bgipc/output/html/multipage/pipes.html

    .include "../pipe.inc"
    .equ    SYS_WRITEV, 66
    .section .rodata
sentence:
    .ascii  "this is the test sentence"
sentence_end:
    .equ    width, 25
error:
    .ascii  "pipe call error"
error_end:

    .section .data
writing:
    .ascii  "writing to file descriptor #"
writing_end:
write_fd:
    .skip   21
reading:
    .ascii  "reading from file descriptor #"
reading_end:
read_fd:
    .skip   21
quote:
    .ascii  "read \""
quote_prefix_end:
buffer:
    .skip   width
buffer_end:
ending:
    .ascii  "\"\n"
ending_end:
quote_end:

    .ifndef separate
    .section .bss
    .balign 8
vectors:
    .skip   7*16

    .macro  vector label, length
    lla     a3, \label
    .ifb    \length
    lla     a4, \label\()_end
    sub     a4, a4, a3
    .else
    mv      a4, \length
    .endif
    sd      a3, 0(a5)
    sd      a4, 8(a5)
    addi    a5, a5, 16
    add     s3, s3, a4
    .endm
    .endif

    .section .text
    .p2align 2
# Linux entry. Retain the two formatted lengths in s1 and s2.
# Report the exact transfer on stdout, returning 1 on failure.
    .global _start
    .type   _start, @function
_start:
    open_pipe
    lw      a0, writer
    lla     a1, writing
    lla     a2, writing_end
    sub     a2, a2, a1
    call    decimal_line
    mv      s1, a2
    .ifdef  separate
    li      a0, STDOUT
    call    write_span
    bltz    a0, .Lbad
    .endif
    lw      a0, writer
    send    sentence
    bltz    a0, .Lbad
    close_end writer
    lw      a0, reader
    lla     a1, reading
    lla     a2, reading_end
    sub     a2, a2, a1
    call    decimal_line
    mv      s2, a2
    .ifdef  separate
    li      a0, STDOUT
    call    write_span
    bltz    a0, .Lbad
    .endif
    receive buffer, width
    bnez    a0, .Lbad
    close_end reader
    .ifdef  separate
    li      a0, STDOUT
    send    quote
    bltz    a0, .Lbad
    .else
    lla     a5, vectors
    mv      s3, zero
    vector  writing
    sub     s1, s1, a4
    vector  write_fd, s1
    vector  reading
    sub     s2, s2, a4
    vector  read_fd, s2
    lla     t0, quote_prefix_end
    lla     t1, quote
    sub     t0, t0, t1
    vector  quote, t0
    vector  buffer
    vector  ending
.Lretry:
    li      a0, STDOUT
    lla     a1, vectors
    li      a2, 7
    li      a7, SYS_WRITEV
    ecall
    li      t6, -EINTR
    beq     a0, t6, .Lretry
    bne     a0, s3, .Lbad
    .endif
    mv      a0, zero
    j       .Lexit
.Lpipe_error:
    li      a0, 2
    send    error
.Lbad:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
