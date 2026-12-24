# =============================================================================
# Project:      asm-linux-maintenance
# File:         wait_child.s
# Description:  Reap one Linux child with the supplied wait4 selector.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .equ    SYS_WAIT4, 260
    .section .text
    .p2align 2

# wait_child takes a0=PID, zero for the current process group, or -1
# for any child. Return PID in a0 and raw status in a1, or negative errno
# and zero. Clobber a0-a4, a7 and t6. May block. Retry interrupted waits.
    .global wait_child
    .type   wait_child, @function
wait_child:
    .cfi_startproc
    addi    sp, sp, -16
    .cfi_def_cfa_offset 16
    mv      a4, a0                  # Linux returns errno in the argument register
.Lretry:
    mv      a0, a4
    mv      a1, sp
    mv      a2, zero
    mv      a3, zero
    li      a7, SYS_WAIT4
    ecall
    li      t6, -EINTR
    beq     a0, t6, .Lretry
    mv      a1, zero
    bltz    a0, .Ldone
    lw      a1, 0(sp)
.Ldone:
    addi    sp, sp, 16
    .cfi_def_cfa_offset 0
    ret
    .cfi_endproc
    .size   wait_child, .-wait_child

    .section .note.GNU-stack,"",@progbits
