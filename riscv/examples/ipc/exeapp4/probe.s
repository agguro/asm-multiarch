# =============================================================================
# Project:      asm-linux-maintenance
# File:         probe.s
# Description:  Check two synthetic environment entries and report argv.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .rodata
display:
    .asciz  "DISPLAY=:0"
search:
    .asciz  "PATH=/usr/bin"

    .include "linux.inc"
    .section .text
    .p2align 2

# Compare one environment string up to and including the terminating NUL.
    .macro  expect offset, value
    ld      a0, \offset(sp)
    beqz    a0, .Lbad
    lla     a1, \value
.Lbyte\@:
    lbu     a2, 0(a0)
    addi    a0, a0, 1
    lbu     a3, 0(a1)
    addi    a1, a1, 1
    bne     a2, a3, .Lbad
    bnez    a2, .Lbyte\@
    .endm

# Linux entry. For argc 2, envp begins four slots above sp.
# Return 1 on malformed input or write failure and zero otherwise.
    .global _start
    .type   _start, @function
_start:
    ld      a0, 0(sp)
    li      t6, 2
    bne     a0, t6, .Lbad
# QEMU user mode can reverse envp. Check both complete entries.
    ld      a0, 32(sp)
    beqz    a0, .Lbad
    lbu     a0, 0(a0)
    li      t6, 'P'
    beq     a0, t6, .Lpath_first
    expect  32, display
    expect  40, search
    j       .Lend_env
.Lpath_first:
    expect  32, search
    expect  40, display
.Lend_env:
    ld      a0, 48(sp)
    bnez    a0, .Lbad
    li      s1, 1
.Larg:
    slli    t0, s1, 3
    add     t0, sp, t0
    ld      a1, 0(t0)
    li      a2, 0
.Lscan:
    add     t0, a1, a2
    lbu     a3, 0(t0)
    addi    a2, a2, 1               # Include the NUL to show boundaries
    bnez    a3, .Lscan
    li      a0, STDOUT
    call    write_span
    bltz    a0, .Lbad
    addi    s1, s1, 1
    li      t6, 3
    bltu    s1, t6, .Larg
    li      a0, 0
    j       .Lexit
.Lbad:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
