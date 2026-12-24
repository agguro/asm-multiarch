# =============================================================================
# Project:      asm-linux-maintenance
# File:         exec.inc
# Description:  Resolve a sibling relative to the launcher and exec in a child.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .equ    SYS_CLONE, 220
    .equ    SYS_EXECVE, 221
    .equ    SYS_READLINKAT, 78
    .equ    SIGCHLD, 17
    .equ    AT_FDCWD, -100
    .equ    PATH_LIMIT, 4096
    .section .rodata
self:
    .asciz  "/proc/self/exe"
fork_error:
    .ascii  "fork error\n"
fork_error_end:
wait_error:
    .ascii  "wait4 error\n"
wait_error_end:
exec_error:
    .ascii  "execve error\n"
exec_error_end:

    .section .bss
path:
    .skip   PATH_LIMIT + filename_len

    .section .text
    .p2align 2
# Linux entry, no arguments. Use clone with SIGCHLD and separate memory
# for fork semantics. Parent reaps exactly this child and propagates its
# status. Clone or wait failure exits 1. Failed child setup exits 127.
    .global _start
    .type   _start, @function
_start:
    li      a0, SIGCHLD
    mv      a1, zero
    mv      a2, zero
    mv      a3, zero
    mv      a4, zero
    li      a7, SYS_CLONE
    ecall
    bltz    a0, .Lfork_error
    beqz    a0, .Lchild
    call    wait_child
    bltz    a0, .Lwait_error
    andi    t5, a1, 127
    bne     t5, zero, .Lwait_error
    srli    a0, a1, 8
    andi    a0, a0, 255
    j       .Lexit
.Lchild:
    li      a0, AT_FDCWD
    lla     a1, self
    lla     a2, path
    li      a3, PATH_LIMIT
    li      a7, SYS_READLINKAT
    ecall
    li      t6, PATH_LIMIT
    bgeu    a0, t6, .Lexec_error
    add     a3, a2, a0
.Lslash:
    beq     a3, a2, .Lexec_error
    addi    a3, a3, -1
    lbu     a4, 0(a3)
    li      t6, '/'
    bne     a4, t6, .Lslash
    addi    a3, a3, 1
    lla     a4, filename
.Lcopy:
    lbu     a5, 0(a4)
    addi    a4, a4, 1
    sb      a5, 0(a3)
    addi    a3, a3, 1
    bnez    a5, .Lcopy
    vectors                         # a1 argv, a2 envp, sp remains aligned
    lla     a0, path
    li      a7, SYS_EXECVE
    ecall
.Lexec_error:
    lla     a1, exec_error
    lla     a2, exec_error_end
    sub     a2, a2, a1
    li      s1, 127
    j       .Lreport
.Lfork_error:
    lla     a1, fork_error
    lla     a2, fork_error_end
    sub     a2, a2, a1
    j       .Lbad
.Lwait_error:
    lla     a1, wait_error
    lla     a2, wait_error_end
    sub     a2, a2, a1
.Lbad:
    li      s1, 1
.Lreport:
    li      a0, 2
    call    write_span
    mv      a0, s1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
