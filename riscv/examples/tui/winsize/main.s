# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Read four unsigned 16-bit window dimensions from stdout.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .equ    SYS_IOCTL, 29
    .equ    TIOCGWINSZ, 0x5413
    .equ    FIELDS, 4
    .equ    CAPACITY, 5

    .section .rodata
labels:
    .asciz  "rows    : "
    .equ    STRIDE, 11               # Ten visible bytes and NUL
    .asciz  "columns : "
    .asciz  "xpixels : "
    .asciz  "ypixels : "

    .section .bss
    .balign 2
dimensions:
    .skip   2 * FIELDS
digits:
    .skip   CAPACITY
newline:
    .skip   1

    .section .text
    .p2align 2
# Linux entry, no arguments. Output four labeled lines and exit 0.
# Exit 1 for failed ioctl, formatting or write.
    .global _start
    .type   _start, @function
_start:
    lla     s1, dimensions
    li      a0, STDOUT
    li      a1, TIOCGWINSZ
    mv      a2, s1
    li      a7, SYS_IOCTL
    ecall
    bnez    a0, .Lbad
    lla     s2, labels
    li      s3, FIELDS
    lla     s4, newline
    li      t0, 10
    sb      t0, 0(s4)
.Lfield:
    li      a0, STDOUT
    mv      a1, s2
    .ifdef  ARCHIVE
    li      a2, (STRIDE-1)
    call    write_span
    .else
    call    print_stringz
    .endif
    bltz    a0, .Lbad
    lhu     a0, 0(s1)
    addi    s1, s1, 2
    .ifdef  ARCHIVE
    mv      a1, s4
    li      a3, 10
.Ldigit:
    divu    a4, a0, a3
    remu    a5, a0, a3
    addi    a5, a5, '0'
    addi    a1, a1, -1
    sb      a5, 0(a1)
    mv      a0, a4
    bnez    a0, .Ldigit             # 2560 / 10 has a zero low byte
    sub     a2, s4, a1
    .else
    lla     a1, digits
    li      a2, CAPACITY
    call    u64toa
    bnez    a0, .Lbad
    .endif
    addi    a2, a2, 1               # Include the adjacent newline
    li      a0, STDOUT
    call    write_span
    bltz    a0, .Lbad
    addi    s2, s2, STRIDE
    addi    s3, s3, -1
    bne     s3, zero, .Lfield
    li      a0, 0
    j       .Lexit
.Lbad:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
