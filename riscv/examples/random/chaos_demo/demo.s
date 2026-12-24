# =============================================================================
# Project:      asm-linux-maintenance
# File:         demo.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Show one automatic seed sample and one fixed seed sample.
# Architecture: RISC-V 64 | Linux RV64GC LP64D with V 1.0
# =============================================================================

    .include "linux.inc"
    .section .text
    .p2align 2
# No arguments. Caller checks HWCAP V. Return zero or one in a0
# for success or failed output. Clobbers LP64D volatile state.
    .global chaos_run
    .type   chaos_run, @function
chaos_run:
    addi    sp, sp, -48
    sd      s1, 0(sp)
    sd      ra, 8(sp)
    li      s1, 2
    li      a0, 0
.Lsample:
    call    init_entropy
    call    get_random_number
    call    qwordbin2hexascii
    sd      a0, 16(sp)
    sd      a1, 24(sp)
    li      t0, 10
    sb      t0, 32(sp)
    li      a0, STDOUT
    addi    a1, sp, 16
    li      a2, 17
    call    write_span
    bltz    a0, .Lfailed
    li      a0, 0x1234567890abcdef
    addi    s1, s1, -1
    bne     s1, zero, .Lsample
    li      a0, 0
    j       .Lreturn
.Lfailed:
    li      a0, 1
.Lreturn:
    ld      s1, 0(sp)
    ld      ra, 8(sp)
    addi    sp, sp, 48
    ret
    .size   chaos_run, .-chaos_run

    .section .note.GNU-stack,"",@progbits
