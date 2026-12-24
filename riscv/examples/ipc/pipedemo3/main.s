# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Display a parent message in plain or counted pipe reads.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "../pipe.inc"

    .section .rodata
message:
    .ascii  "One of the fundamental features that makes Linux and other Unices useful is the 'pipe'."
    .ascii  "Pipes allow separate processes to communicate without having been designed explicitly "
    .ascii  "to work together. This allows tools quite narrow in their function to be combined in complex ways."
message_end:
pipe_error:
    .ascii  "pipe error"
pipe_error_end:
fork_error:
    .ascii  "fork error"
fork_error_end:
failed:
    .ascii  "Child failed\n"
failed_end:
finished:
    .ascii  "Child finished\n"
    .ifndef counted
    .ascii  "\n"
    .endif
finished_end:
suffix:
    .ifdef  counted
    .ascii  " | received by child"
    .equ    width, 8
    .else
    .equ    width, 40
    .endif
    .ascii  "\n"
suffix_end:

    .section .data
line:
    .ifdef  counted
    .ascii  "  chars | "
    .endif

buffer:
    .skip   width+(suffix_end-suffix)

    .section .text
    .p2align 2
# Linux entry. Send the entire paragraph and wait for the child's
# output before reporting completion. Return 1 on failure.
    .global _start
    .type   _start, @function
_start:
    open_pipe
    fork_pipe
    close_end reader
    lw      a0, writer
    send    message
    mv      s2, a0
    close_end writer                # The child reads until EOF
    mv      a0, s1
    call    wait_child
    bltz    a0, .Lfailed
    bnez    a1, .Lfailed
    bltz    s2, .Lbad
    li      a0, STDOUT
    send    finished
    bltz    a0, .Lbad
    j       .Lok
.Lchild:
    close_end writer
.Lread:
    lw      a0, reader
    lla     a1, buffer
    li      a2, width
    li      a7, SYS_READ
    ecall
    li      t6, -EINTR
    beq     a0, t6, .Lread
    bltz    a0, .Lbad
    beqz    a0, .Lclose
    add     a3, a1, a0              # Use the actual length on the last row
    lla     a4, suffix
    lla     a5, suffix_end
    sub     a5, a5, a4
.Lappend:
    lbu     a6, 0(a4)
    addi    a4, a4, 1
    sb      a6, 0(a3)
    addi    a3, a3, 1
    addi    a5, a5, -1
    bne     a5, zero, .Lappend
    lla     a1, line
    .ifdef  counted
    addi    a0, a0, '0'             # At most eight bytes
    sb      a0, 0(a1)
    .endif
    sub     a2, a3, a1
    li      a0, STDOUT
    call    write_span
    bltz    a0, .Lbad
    j       .Lread
.Lclose:
    close_end reader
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
.Lfailed:
    li      a0, 2
    send    failed
.Lbad:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
