# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Copy a sized file bytewise and report Linux errno in hexadecimal.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux/file.inc"
    .include "linux.inc"
    .equ    NIBBLES, 16

    .section .rodata
.Lusage:
    .ascii  "usage: readfile filename\n"
.LUSAGE_end:
.Lmessage:
    .ascii  "The program terminated with error: 0x"
.LMESSAGE_end:
.Lnewline:
    .byte   10

    .section .bss
    .balign 8
.Lstat:
    .skip   STAT_BYTES
.Lbyte:
    .skip   1
.Lhex:
    .skip   NIBBLES + 1

    .section .text
    .p2align 2
# Linux initial stack, one path argument. Keep the descriptor in s1
# and remaining snapshot length in s2. Exit 2 for usage, 1 for I/O
# failure or 0 after a successful copy.
    .global _start
    .type   _start, @function
_start:
    ld      t0, 0(sp)
    li      t6, 2
    bne     t0, t6, .Lusage_error
    li      a0, AT_FDCWD
    ld      a1, 16(sp)
    li      a2, O_CLOEXEC
    li      a3, 0
    li      a7, SYS_OPENAT
    ecall
    bltz    a0, .Lreport
    mv      s1, a0
    lla     a1, .Lstat
    li      a7, SYS_FSTAT
    ecall
    bltz    a0, .Lcleanup
    lla     t0, .Lstat
    ld      s2, STAT_SIZE(t0)
    ble     s2, zero, .Lclose
.Lread:
    mv      a0, s1
    lla     a1, .Lbyte
    li      a2, 1
    li      a7, SYS_READ
    ecall
    li      t6, -EINTR
    beq     a0, t6, .Lread
    bltz    a0, .Lcleanup
    beqz    a0, .Lclose             # File shrank after the size snapshot
    li      a0, STDOUT
    call    write_span
    bltz    a0, .Lcleanup
    addi    s2, s2, -1
    bne     s2, zero, .Lread
    li      a0, STDOUT
    lla     a1, .Lnewline
    li      a2, 1
    call    write_span
    bltz    a0, .Lcleanup
.Lclose:
    mv      a0, s1
    li      a7, SYS_CLOSE
    ecall
    bltz    a0, .Lreport
    j       .Lexit
.Lusage_error:
    li      a0, STDOUT
    lla     a1, .Lusage
    lla     a2, .LUSAGE_end
    sub     a2, a2, a1
    call    write_span
    li      a0, 2
    j       .Lexit
.Lcleanup:
    mv      s3, a0                  # Preserve the first failure across close
    mv      a0, s1
    li      a7, SYS_CLOSE
    ecall
    mv      a0, s3
.Lreport:
    neg     s3, a0
    li      a0, STDOUT
    lla     a1, .Lmessage
    lla     a2, .LMESSAGE_end
    sub     a2, a2, a1
    call    write_span
    lla     a1, .Lhex
    li      a2, 0
    li      t0, NIBBLES
.Ldigit:
    .if     ARCHIVE
    li      t1, 0
    .rept   4
    srli    t2, s3, 63              # Save the outgoing bit explicitly
    slli    s3, s3, 1
    slli    t1, t1, 1
    or      t1, t1, t2
    .endr
    .else
    srli    t2, s3, 60
    slli    s3, s3, 4
    or      s3, s3, t2
    andi    t1, s3, 15
    .endif
    bnez    a2, .Lencode
    beqz    t1, .Lnext
.Lencode:
    addi    t2, t1, 7
    li      t6, 9
    bleu    t1, t6, .Lascii
    mv      t1, t2
.Lascii:
    addi    t1, t1, '0'
    add     t2, a1, a2
    sb      t1, 0(t2)
    addi    a2, a2, 1
.Lnext:
    addi    t0, t0, -1
    bne     t0, zero, .Ldigit
    li      t1, 10
    add     t2, a1, a2
    sb      t1, 0(t2)
    addi    a2, a2, 1
    li      a0, STDOUT
    call    write_span
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
