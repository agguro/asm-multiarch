# =============================================================================
# Project:      asm-linux-maintenance
# File:         output_test.s
# Description:  Exercise descriptor I/O with bounded private pipes.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .equ    PAYLOAD, 8192
    .equ    EBADF, 9
    .equ    EAGAIN, 11

    .section .rodata
message:
    .asciz  "abc\0ignore"
binary:
    .ascii  "a\0b"
payload:
    .fill   PAYLOAD, 1, 0x5a

    .section .text
    .p2align 2

# No extra arguments select normal and invalid writes. One selects a
# full nonblocking pipe, two select record input. Exit one on mismatch.
    .global _start
    .type   _start, @function
_start:
    ld      t0, 0(sp)
    li      t1, 4
    beq     t0, t1, .Larray
    li      t1, 3
    beq     t0, t1, .Linput
    li      t1, 2
    beq     t0, t1, .Lpartial
    li      a0, STDOUT
    lla     a1, message
    call    print_stringz
    li      t0, 3
    bne     a0, t0, .Lfail
    li      a0, STDOUT
    lla     a1, binary
    li      a2, 3
    call    write_span
    li      t0, 3
    bne     a0, t0, .Lfail
    li      a0, -1
    li      a1, 0
    li      a2, 0
    call    write_span
    bnez    a0, .Lfail
    li      a0, -1
    lla     a1, message+3
    call    print_stringz
    bnez    a0, .Lfail
    li      a0, -1
    lla     a1, message
    call    print_stringz
    li      t0, -EBADF
    bne     a0, t0, .Lfail
    j       .Lpass
.Larray:
    # Three arguments select a count, wrap width and 256-byte array.
    addi    sp, sp, -272
    li      a0, STDIN
    mv      a1, sp
    li      a2, 272
    call    read_exact
    bnez    a0, .Lfail
    li      a0, -1
    li      a1, 0
    li      a2, 0
    li      a3, 3
    call    print_uint8array
    bnez    a0, .Lfail
    li      a0, -1
    addi    a1, sp, 16
    li      a2, 2
    li      a3, 1
    call    print_uint8array
    li      t0, -EBADF
    bne     a0, t0, .Lfail
    li      a0, STDOUT
    addi    a1, sp, 16
    ld      a2, 0(sp)
    ld      a3, 8(sp)
    li      t0, 256
    bgtu    a2, t0, .Lfail
    call    print_uint8array
    bnez    a0, .Lfail
    j       .Lpass
.Linput:
    li      s0, PAYLOAD
    sub     sp, sp, s0
    li      a0, -1
    mv      a1, sp
    li      a2, 0
    call    read_exact
    bnez    a0, .Lfail
    li      a0, -1
    li      a2, 1
    call    read_exact
    li      t0, -EBADF
    bne     a0, t0, .Lfail
    li      a0, STDIN
    mv      a1, sp
    mv      a2, s0
    call    read_exact
    snez    t0, a2
    bne     a0, t0, .Lfail
    add     t0, a1, a2
    add     t1, sp, s0
    bne     t0, t1, .Lfail
    li      a0, STDOUT
    mv      a1, sp
    sub     a2, s0, a2
    call    write_span
    bltz    a0, .Lfail
    j       .Lpass
.Lpartial:
    li      a0, STDOUT
    lla     a1, payload
    li      a2, PAYLOAD
    call    write_span
    li      t0, -EAGAIN             # The first half filled the pipe.
    bne     a0, t0, .Lfail
.Lpass:
    li      a0, 0
    j       .Lexit
.Lfail:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
