# =============================================================================
# Project:      asm-linux-maintenance
# File:         launch.inc
# Description:  Launch a fixed archive command with an empty environment.
# Memory Layout:
#   Reserve 48 bytes for up to four pointers and two null terminators.
#   Build backwards with a1 to keep SP aligned even between arguments.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .equ    SYS_CLONE, 220
    .equ    SYS_EXECVE, 221
    .equ    SIGCHLD, 17
    .equ    STDERR, 2
    .section .rodata
fork_error:
    .ascii  "fork error\n"
fork_error_end:
wait_error:
    .ascii  "wait4 error\n"
wait_error_end:
exec_error:
    .ascii  "execve error\n"
exec_error_end:

    .macro  argument name
    lla     a0, \name
    addi    a1, a1, -8
    sd      a0, 0(a1)
    .endm

    .section .text
    .p2align 2

# Process entry, no user arguments. Parent returns the utility status,
# 128 plus signal, or 1 for clone or wait failure. Child exits 127 on
# failed execve. Use only in an isolated synthetic working directory.
    .global _start
    .type   _start, @function
_start:
    li      a0, SIGCHLD             # RISC-V 64 fork equivalent via clone
    mv      a1, zero
    mv      a2, zero
    mv      a3, zero
    mv      a4, zero
    li      a7, SYS_CLONE
    ecall
    bltz    a0, .Lfork
    beqz    a0, .Lchild
    li      a0, WAIT_SELECTOR
    call    wait_child
    bltz    a0, .Lwait
    andi    a0, a1, 127
    bnez    a0, .Lsignal
    srli    a0, a1, 8
    andi    a0, a0, 255
    j       .Lexit
.Lsignal:
    addi    a0, a0, 128
    j       .Lexit
.Lchild:
    addi    sp, sp, -48
    addi    a2, sp, 40
    sd      zero, 0(a2)             # Empty envp
    mv      a1, a2
    build_arguments
    lla     a0, command
    li      a7, SYS_EXECVE
    ecall
    addi    sp, sp, 48
    lla     a1, exec_error
    lla     a2, exec_error_end
    sub     a2, a2, a1
    li      s1, 127
    j       .Lreport
.Lfork:
    lla     a1, fork_error
    lla     a2, fork_error_end
    sub     a2, a2, a1
    j       .Lfailure
.Lwait:
    lla     a1, wait_error
    lla     a2, wait_error_end
    sub     a2, a2, a1
.Lfailure:
    li      s1, 1
.Lreport:
    li      a0, STDERR
    call    write_span
    mv      a0, s1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
