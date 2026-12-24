# =============================================================================
# Project:      asm-linux-maintenance
# File:         probe.s
# Description:  Apply an ECC routine to fixed-width records in a regular file.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .equ    BLOCK, 4096
    .ifdef  verify_bit
    .equ    RECORD, 16              # Quadword and convention
    .else
    .equ    RECORD, 8
    .endif
    .section .bss
    .balign 16
buffer:
    .skip   BLOCK
    .section .text
    .p2align 2
# Linux entry. Each little-endian record yields one byte in place.
# s1 walks input, s2 marks its end and s3 advances behind s1.
# Return 1 on incomplete records or I/O failure.
    .global _start
    .type   _start, @function
_start:
.Lread:
    li      a0, STDIN
    lla     a1, buffer
    li      a2, BLOCK
    li      a7, SYS_READ
    ecall
    beqz    a0, .Lexit
    bltz    a0, .Lbad
    andi    t5, a0, (RECORD-1)
    bne     t5, zero, .Lbad
    lla     s1, buffer
    add     s2, s1, a0
    mv      s3, s1
.Lrecord:
    ld      a0, 0(s1)
    addi    s1, s1, 8
    .ifdef  verify_bit
    ld      a1, 0(s1)
    addi    s1, s1, 8
    .ifdef  high_bit
    call    checkparity63
    slli    t0, a1, 1
    or      a0, a0, t0              # Pack prediction alongside match
    .else
    call    checkparity
    .endif
    .else
    .ifdef  encode
    call    hamming84
    .else
    call    parity64
    .endif
    .endif
    sb      a0, 0(s3)
    addi    s3, s3, 1
    bltu    s1, s2, .Lrecord
    li      a0, STDOUT
    lla     a1, buffer
    sub     a2, s3, a1
    call    write_span
    bgez    a0, .Lread
.Lbad:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
