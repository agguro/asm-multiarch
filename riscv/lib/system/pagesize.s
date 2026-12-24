# =============================================================================
# Project:      asm-linux-maintenance
# File:         pagesize.s
# Description:  Probe anonymous mapping alignment with doubling spans.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# Source:       https://stackoverflow.com/questions/3351940/detecting-the-memory-page-size/3351960#3351960
# =============================================================================

    .equ    SYS_MMAP, 222
    .equ    SYS_MUNMAP, 215
    .equ    PRIVATE_ANON, 0x22
    .equ    EINVAL, 22
    .section .text
    .p2align 2
# No input. Return page size or -1 in a0. Clobbers a1–a7, t0 and t6.
# Probe only our own inaccessible mappings. Never unmap a half twice.
    .global pagesize
    .type   pagesize, @function
pagesize:
    li      a6, 1
.Lprobe:
    li      a0, 0
    slli    a1, a6, 1
    li      a2, 0                   # PROT_NONE
    li      a3, PRIVATE_ANON
    li      a4, -1
    li      a5, 0
    li      a7, SYS_MMAP
    ecall
    bltz    a0, .Lfailed
    mv      t0, a0
    add     a0, t0, a6
    mv      a1, a6
    li      a7, SYS_MUNMAP
    ecall
    mv      a5, a0
    mv      a0, t0
    beqz    a5, .Lrelease           # Only the first half remains
    slli    a1, a6, 1               # Midpoint rejected, release full span
.Lrelease:
    li      a7, SYS_MUNMAP
    ecall
    bnez    a0, .Lfailed
    mv      a0, a6
    beqz    a5, .Ldone
    li      t6, -EINVAL
    bne     a5, t6, .Lfailed
    slli    a6, a6, 1
    srli    t6, a6, 62
    beqz    t6, .Lprobe         # Keep doubled span representable
.Lfailed:
    li      a0, -1
.Ldone:
    ret
    .size   pagesize, .-pagesize

    .section .note.GNU-stack,"",@progbits
