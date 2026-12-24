# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Pass three fixed-size messages through one anonymous pipe.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "../pipe.inc"
    .equ    width, 8
    .section .rodata
messages:
    .ascii  "hello #1hello #2hello #3"
error:
    .ascii  "pipe error"
error_end:

    .section .data
line:
    .skip   width
    .byte   10
line_end:

    .section .text
    .p2align 2
# Linux entry. The three records fit in an empty pipe, allowing one
# process to finish writing before reading. Exit 1 on any I/O failure.
    .global _start
    .type   _start, @function
_start:
    open_pipe
    lla     s1, messages
    li      s2, 3
.Lwrite:
    lw      a0, writer
    mv      a1, s1
    li      a2, width
    call    write_span
    bltz    a0, .Lbad
    addi    s1, s1, width
    addi    s2, s2, -1
    bne     s2, zero, .Lwrite
    close_end writer
    li      s2, 3
.Lread:
    receive line, width
    bnez    a0, .Lbad
    li      a0, STDOUT
    send    line
    bltz    a0, .Lbad
    addi    s2, s2, -1
    bne     s2, zero, .Lread
    close_end reader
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
