# =============================================================================
# Project:      asm-linux-maintenance
# File:         sleep.s
# Description:  Request a whole-second delay and expose the raw kernel status.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .equ    SYS_NANOSLEEP, 101
    .section .text
    .p2align 2
# Signed seconds in a0. Return zero or negative errno including -EINTR.
# Clobbers a1 and a7. Use a private 16-byte Linux timespec.
    .global sleep
    .type   sleep, @function
sleep:
    .cfi_startproc
    addi    sp, sp, -16
    sd      a0, 0(sp)
    sd      zero, 8(sp)
    .cfi_adjust_cfa_offset 16
    mv      a0, sp
    li      a1, 0                   # No remaining interval or automatic retry
    li      a7, SYS_NANOSLEEP
    ecall
    addi    sp, sp, 16
    .cfi_adjust_cfa_offset -16
    ret
    .cfi_endproc
    .size   sleep, .-sleep

    .section .note.GNU-stack,"",@progbits
