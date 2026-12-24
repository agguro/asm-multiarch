# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Send three numbered greetings from a child to its parent.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "../pipe.inc"

    .section .data
greeting:
    .ascii  "hello #1\n"
greeting_end:
    .equ    width, 9                # Eight characters and LF
    .equ    total, width*3
    .section .rodata
heading:
    .ascii  "Parent received: \n"
heading_end:
pipe_error:
    .ascii  "pipe call error"
pipe_error_end:
fork_error:
    .ascii  "fork error"
fork_error_end:

    .section .bss
buffer:
    .skip   total
buffer_end:

    .section .text
    .p2align 2
# Linux entry. The parent prints only a full transfer from a child
# that exited normally with status zero. Any failure exits 1.
    .global _start
    .type   _start, @function
_start:
    open_pipe
    fork_pipe
    close_end writer                # Allow EOF if the child exits early
    receive buffer, total
    mv      s2, a0
    close_end reader
    mv      a0, s1
    call    wait_child
    bltz    a0, .Lbad
    bnez    a1, .Lbad
    bnez    s2, .Lbad
    li      a0, STDOUT
    send    heading
    bltz    a0, .Lbad
    li      a0, STDOUT
    send    buffer
    bltz    a0, .Lbad
    j       .Lok
.Lchild:
    close_end reader
    li      s2, 3
    lla     s3, greeting+width-2
.Lsend:
    lw      a0, writer
    send    greeting
    bltz    a0, .Lbad
    lbu     a1, 0(s3)
    addi    a1, a1, 1
    sb      a1, 0(s3)               # Only the child modifies its copy
    addi    s2, s2, -1
    bne     s2, zero, .Lsend
    close_end writer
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
.Lbad:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
