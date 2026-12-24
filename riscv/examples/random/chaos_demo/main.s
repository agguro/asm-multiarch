# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Check V 1.0 before calling the sample printer.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .section .text
    .p2align 2
# Exit 77 if the display converter is unavailable. Test consumers
# verify display-order results before returning chaos_run status.
    .global _start
    .type   _start, @function
_start:
    ld      t0, 0(sp)
    addi    t1, sp, 16
    slli    t0, t0, 3
    add     t1, t1, t0
.Lenv:
    ld      t0, 0(t1)
    addi    t1, t1, 8
    bnez    t0, .Lenv
.Laux:
    ld      t0, 0(t1)
    ld      t2, 8(t1)
    addi    t1, t1, 16
    beqz    t0, .Lunsupported
    li      t6, 16
    bne     t0, t6, .Laux
    li      t0, 1<<21
    and     t2, t2, t0
    beqz    t2, .Lunsupported
    .ifdef  verify
    lla     s1, vectors
    li      s2, 4
.Lcheck:
    ld      a0, 0(s1)
    addi    s1, s1, 8
    .option push
    .option arch, +v
    vsetvli t0, zero, e8, m4, ta, ma
    vmv.v.i v8, 13
    call    qwordbin2hexascii
    ld      t0, 0(s1)
    ld      t1, 8(s1)
    addi    s1, s1, 16
    bne     a0, t0, .Lbad
    bne     a1, t1, .Lbad
    .ifndef chaos_volatile
    vsetvli t0, zero, e8, m4, ta, ma
    vmsne.vi v0, v8, 13
    vfirst.m t0, v0
    bgez    t0, .Lbad
    .endif
    .option pop
    addi    s2, s2, -1
    bne     s2, zero, .Lcheck
    .endif
    call    chaos_run
    j       .Lexit
.Lbad:
    li      a0, 2
    j       .Lexit
.Lunsupported:
    li      a0, 77
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .ifdef  verify
    .section .rodata
    .balign 8
vectors:
    .quad   0
    .ascii  "0000000000000000"
    .quad   0x0123456789abcdef
    .ascii  "0123456789ABCDEF"
    .quad   -1
    .ascii  "FFFFFFFFFFFFFFFF"
    .quad   0xabcdef0123456789
    .ascii  "ABCDEF0123456789"
    .endif
    .section .note.GNU-stack,"",@progbits
