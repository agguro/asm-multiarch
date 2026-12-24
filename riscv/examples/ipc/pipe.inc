# =============================================================================
# Project:      asm-linux-maintenance
# File:         pipe.inc
# Description:  Create anonymous pipes and transfer fixed records.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .equ    SYS_PIPE2, 59
    .equ    SYS_CLOSE, 57

    .section .bss
    .balign 4
reader:
    .skip   4
writer:
    .skip   4

    .macro  open_pipe
    lla     a0, reader
    mv      a1, zero                # No flags, matching pipe semantics
    li      a7, SYS_PIPE2
    ecall
    bltz    a0, .Lpipe_error
    .endm

    .macro  close_end descriptor
    lw      a0, \descriptor
    li      a7, SYS_CLOSE
    ecall
    .endm

# Supply the descriptor in a0. Return the write_span result in a0.
    .macro  send label
    lla     a1, \label
    lla     a2, \label\()_end
    sub     a2, a2, a1
    call    write_span
    .endm

# Fill one fixed record. Nonzero a0 means early EOF or read failure.
    .macro  receive label, length
    lw      a0, reader
    lla     a1, \label
    li      a2, \length
    call    read_exact
    .endm

    .equ    SYS_CLONE, 220
    .equ    SIGCHLD, 17
# Return the child PID in s1 in the parent. The child has a separate
# address space and inherited descriptors.
    .macro  fork_pipe
    li      a0, SIGCHLD
    mv      a1, zero
    mv      a2, zero
    mv      a3, zero
    mv      a4, zero
    li      a7, SYS_CLONE
    ecall
    bltz    a0, .Lfork_error
    beqz    a0, .Lchild
    mv      s1, a0
    .endm
