# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Credits:      Buffer clearing adapted from GunnerInc (DreamInCode).
# Description:  Echo a bounded line and drain excess input through LF or EOF.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .equ    LIMIT, 15
    .equ    LF, 10
    .include "linux.inc"

    .section .rodata
.Lprompt:
    .if     ARCHIVE
    .ascii  "Enter some text, only first 15 characters will be replied: "
    .else
    .ascii  "Enter text (max 15 chars): "
    .endif
.Lprompt_end:

    .section .bss
.Lline:
    .skip   LIMIT + 1
.Lscratch:
    .skip   1

    .section .text
    .p2align 2
# Linux entry. Retain up to 15 bytes from one line and drain to LF or EOF.
# Read a byte per syscall so a following line remains available. Exit 1
# on a reported I/O failure and 0 after a successful echo.
    .global _start
    .type   _start, @function
_start:
    li      a0, STDOUT
    lla     a1, .Lprompt
    lla     a2, .Lprompt_end
    sub     a2, a2, a1
    call    write_span
    bltz    a0, .Lerror
    lla     s1, .Lline
    li      s2, 0
.Lnext:
    add     a1, s1, s2
    .if     !ARCHIVE
    li      t6, LIMIT
    bne     s2, t6, .Lread
    lla     a1, .Lscratch           # Archive reuses slot sixteen
    .endif
.Lread:
    li      a0, STDIN
    li      a2, 1
    li      a7, SYS_READ
    ecall
    li      t6, -EINTR
    beq     a0, t6, .Lread
    bltz    a0, .Lerror
    beqz    a0, .Lecho
    lbu     a3, 0(a1)
    li      t6, LF
    beq     a3, t6, .Lecho
    li      t6, LIMIT
    bgeu    s2, t6, .Lnext
    addi    s2, s2, 1
    j       .Lnext
.Lecho:
    li      a3, LF
    add     t0, s1, s2
    sb      a3, 0(t0)
    addi    a2, s2, 1
    mv      a1, s1
    li      a0, STDOUT
    call    write_span
    srli    a0, a0, 63
    j       .Lexit
.Lerror:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
