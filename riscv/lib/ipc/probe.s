# =============================================================================
# Project:      asm-linux-maintenance
# File:         probe.s
# Description:  Check signal delivery, packed digits and child status.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .equ    SYS_CLONE, 220
    .equ    SIGCHLD, 17
    .equ    ECHILD, 10
    .equ    CHILD_STATUS, 37
    .equ    SYS_GETPID, 172
    .equ    SYS_KILL, 129
    .equ    SIGUSR1, 10
    .equ    EINVAL, 22
    .section .bss
deliveries:
    .skip   1
    .section .rodata
expected:
    .ascii  ">18446744073709551615\n!"
    .section .data
message:
    .byte   62
    .skip   21
    .byte   33

    .section .text
    .p2align 2

# Process entry without arguments. Keep selector in s1 and PID in s2.
# Verify the raw status and ECHILD after reaping. Exit 1 on mismatch.
    .global _start
    .type   _start, @function
_start:
    ld      t0, 0(sp)
    li      t1, 2
    beq     t0, t1, .Lkey
    li      a0, 0                   # Signal zero cannot have a handler
    lla     a1, handler
    li      a2, 0
    call    install_signal
    li      t0, -EINVAL
    bne     a0, t0, .Lfail
    li      a0, SIGUSR1
    lla     a1, handler
    li      a2, 0
    call    install_signal
    bnez    a0, .Lfail
    li      a7, SYS_GETPID
    ecall
    blez    a0, .Lfail
    mv      s1, a0
    li      s2, 2
.Lraise:
    mv      a0, s1
    li      a1, SIGUSR1
    li      a7, SYS_KILL
    ecall
    bnez    a0, .Lfail
    addi    s2, s2, -1
    bnez    s2, .Lraise
    lbu     a0, deliveries
    li      t0, 2
    bne     a0, t0, .Lfail
    # Exercise both register boundaries, the prefix and a trailing guard.
    li      a0, -1
    lla     a1, message
    li      a2, 1
    call    decimal_line
    li      a3, 22
    bne     a2, a3, .Lfail
    lla     a3, message
    bne     a1, a3, .Lfail
    lla     a3, expected
.Lcompare:
    lbu     a4, 0(a1)
    lbu     a5, 0(a3)
    bne     a4, a5, .Lfail
    addi    a1, a1, 1
    addi    a3, a3, 1
    addi    a2, a2, -1
    bgez    a2, .Lcompare
    li      s1, -1
.Lspawn:
    li      a0, SIGCHLD             # Separate address space, inherited stack
    mv      a1, zero
    mv      a2, zero
    mv      a3, zero
    mv      a4, zero
    li      a7, SYS_CLONE
    ecall
    bltz    a0, .Lfail
    beqz    a0, .Lchild
    mv      s2, a0
    li      t6, 1
    beq     s1, t6, .Lwait
    mv      a0, s1
.Lwait:
    call    wait_child
    bne     a0, s2, .Lfail
    li      a2, CHILD_STATUS<<8
    bne     a1, a2, .Lfail
    addi    s1, s1, 1
    li      t6, 2
    blt     s1, t6, .Lspawn
    li      a0, -1
    call    wait_child
    li      t6, -ECHILD
    bne     a0, t6, .Lfail
    bnez    a1, .Lfail
    mv      a0, zero
    j       .Lexit
.Lkey:
    ld      a0, 16(sp)
    li      a1, 255
    call    ipc_key
    addi    sp, sp, -16
    sd      a0, 0(sp)
    li      a0, STDOUT
    mv      a1, sp
    li      a2, 8
    li      a7, SYS_WRITE
    ecall
    li      t0, 8
    bne     a0, t0, .Lfail
    li      a0, 0
    j       .Lexit
.Lchild:
    li      a0, CHILD_STATUS
    j       .Lexit
.Lfail:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

# Count self-directed SIGUSR1 and return through the kernel trampoline.
    .type   handler, @function
handler:
    li      t0, SIGUSR1
    bne     a0, t0, .Lfail
    lla     a1, deliveries
    lbu     a0, 0(a1)
    addi    a0, a0, 1
    sb      a0, 0(a1)
    ret
    .size   handler, .-handler

    .section .note.GNU-stack,"",@progbits
