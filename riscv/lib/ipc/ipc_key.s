# =============================================================================
# Project:      asm-linux-maintenance
# File:         ipc_key.s
# Description:  Compute a System V IPC key from file metadata and a project byte.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================
# Source http://beej.us/guide/bgipc/output/html/multipage/mq.html

    .equ    SYS_OPENAT, 56
    .equ    SYS_CLOSE, 57
    .equ    SYS_FSTAT, 80
    .equ    O_PATH, 0x200000
    .equ    AT_FDCWD, -100
    .equ    STAT_SIZE, 128
    .section .text
    .p2align 2

# ipc_key takes a terminated path a0 and nonzero project byte a1.
# Return a zero-extended 32-bit key or negative errno in a0.
# Clobber a0-a6, a7 and t0. Reserve one kernel stat on the stack.
    .global ipc_key
    .type   ipc_key, @function
ipc_key:
    .cfi_startproc
    andi    a4, a1, 255
    slli    a4, a4, 24
    mv      a1, a0
    li      a0, AT_FDCWD
    li      a2, O_PATH
    mv      a3, zero
    li      a7, SYS_OPENAT
    ecall
    bltz    a0, .Lreturn
    mv      a5, a0
    addi    sp, sp, -STAT_SIZE
    .cfi_def_cfa_offset STAT_SIZE
    mv      a1, sp
    li      a7, SYS_FSTAT
    ecall
    mv      a6, a0
    mv      a0, a5
    li      a7, SYS_CLOSE
    ecall
    mv      a0, a6
    bnez    a0, .Ldone
    lbu     a1, 0(sp)               # Low eight bits of st_dev
    lhu     a0, 8(sp)               # Low sixteen bits of st_ino
    slli    t0, a1, 16
    or      a0, a0, t0
    or      a0, a0, a4
.Ldone:
    addi    sp, sp, STAT_SIZE
    .cfi_def_cfa_offset 0
.Lreturn:
    ret
    .cfi_endproc
    .size   ipc_key, .-ipc_key

    .section .note.GNU-stack,"",@progbits
