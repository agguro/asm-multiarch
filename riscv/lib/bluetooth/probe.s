# =============================================================================
# Project:      asm-linux-maintenance
# File:         probe.s
# Description:  Round-trip synthetic address strings without opening sockets.
# Memory Layout:
#   Each 48-byte input has 20 text bytes and guarded 8 and 20 byte buffers.
#   Return one status word and both guarded buffers.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .equ    RECORD, 48
    .equ    STATUS, 16
    .equ    BINARY, 21
    .equ    TEXT, 29
    .section .bss
    .balign 4
record:
    .skip   RECORD

    .section .text
    .p2align 2

# Process entry. Read regular file records until EOF, exiting 1 for any
# short transfer or I/O error. Preserve the record address in s1.
    .global _start
    .type   _start, @function
_start:
    lla     s1, record
.Lread:
    li      a0, STDIN
    mv      a1, s1
    li      a2, RECORD
    li      a7, SYS_READ
    ecall
    beqz    a0, .Lexit
    li      t6, RECORD
    bne     a0, t6, .Lerror
    addi    a0, s1, BINARY
    mv      a1, s1
    call    parse_bdaddr
    sw      a0, STATUS(s1)
    bnez    a0, .Lsend
    addi    a0, s1, TEXT
    addi    a1, s1, BINARY
    call    format_bdaddr
.Lsend:
    li      a0, STDOUT
    addi    a1, s1, STATUS
    li      a2, RECORD-STATUS
    call    write_span
    li      t6, RECORD-STATUS
    beq     a0, t6, .Lread
.Lerror:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
