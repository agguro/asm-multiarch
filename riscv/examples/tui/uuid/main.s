# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Format timestamp-derived nibbles in five UUID-style groups.
# Memory Layout: Archive uses 32 bytes and ten 16-byte iovecs. Subtree uses
#                36 printable bytes followed by LF and a NUL terminator.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .equ    SYS_WRITEV, 66
    .equ    DIGITS, 32
    .equ    GROUPS, 5
    .equ    LINE_LEN, DIGITS + GROUPS

    .section .rodata
.Lsizes:
    .byte   8, 4, 4, 4, 12
.Ldash:
    .byte   45
.Llf:
    .byte   10

    .section .bss
    .if     ARCHIVE
    .balign 8
.Lvectors:
    .skip   GROUPS * 32
.Ldigits:
    .skip   DIGITS
    .else
    .section .data
.Ldigits:
    .skip   8
    .byte   45
    .skip   4
    .byte   45
    .skip   4
    .byte   45
    .skip   4
    .byte   45
    .skip   12
    .byte   10, 0
    .endif

    .section .text
    .p2align 2
# Linux entry, no input. Requires a user-readable time CSR.
# Exit 1 for failed or short output. Counter samples may repeat.
    .global _start
    .type   _start, @function
_start:
    lla     s1, .Ldigits
    lla     s2, .Lsizes
    li      s3, GROUPS
    .if     ARCHIVE
    li      s4, DIGITS
    .else
.Lgroup:
    lbu     s4, 0(s2)
    addi    s2, s2, 1
    .endif
.Lsample:
    rdtime  a0
    .if     ARCHIVE
    rdtime  t0
    srli    t0, t0, 32              # First low half and second high half
    slli    t0, t0, 32
    slli    a0, a0, 32
    srli    a0, a0, 32
    or      a0, a0, t0
    .endif
    call    xorshift_step
    andi    a0, a0, 15
    .if     ARCHIVE
    sb      a0, 0(s1)
    addi    s1, s1, 1
    addi    s4, s4, -1
    bne     s4, zero, .Lsample
    lla     s1, .Ldigits
    li      s4, DIGITS
.Lconvert:
    lbu     a0, 0(s1)
    .endif
    addi    t0, a0, ('a'-10)
    addi    t1, a0, '0'
    li      t6, 9
    bleu    a0, t6, .Lnumeric
    mv      t1, t0
.Lnumeric:
    mv      a0, t1
    sb      a0, 0(s1)
    addi    s1, s1, 1
    addi    s4, s4, -1
    .if     ARCHIVE
    bne     s4, zero, .Lconvert

# Build pairs of data and separator iovecs at runtime for PIE.
    lla     s1, .Ldigits
    lla     a1, .Lvectors
    mv      t0, a1
    lla     t1, .Ldash
    lla     t2, .Llf
    li      t3, 1
.Lpair:
    lbu     t4, 0(s2)
    addi    s2, s2, 1
    sd      s1, 0(t0)
    sd      t4, 8(t0)
    addi    t0, t0, 16
    add     s1, s1, t4
    addi    s3, s3, -1
    mv      t5, t1
    bnez    s3, .Lseparator
    mv      t5, t2
.Lseparator:
    sd      t5, 0(t0)
    sd      t3, 8(t0)
    addi    t0, t0, 16
    bne     s3, zero, .Lpair
    li      a0, STDOUT
    li      a2, (2*GROUPS)
    li      a7, SYS_WRITEV
    ecall
    .else
    bnez    s4, .Lsample
    addi    s1, s1, 1               # Step over the prefilled separator
    addi    s3, s3, -1
    bne     s3, zero, .Lgroup
    li      a0, STDOUT
    lla     a1, .Ldigits
    call    print_stringz
    .endif
    li      t6, LINE_LEN
    xor     a0, a0, t6
    snez    a0, a0
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
