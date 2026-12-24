# =============================================================================
# Project:      asm-linux-maintenance
# File:         probe.s
# Description:  Check all CGI reader results in a single-owner process.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .equ    SYS_BRK, 214
    .section .text
    .p2align 2

# Process entry. Echo at most eight bytes. Return reader status or 4 for
# bad padding, metadata, short output or failure to restore the break.
    .global _start
    .type   _start, @function
_start:
    ld      a0, 0(sp)
    addi    a1, sp, 16
    slli    a0, a0, 3
    add     a0, a0, a1
    li      a1, 8
    li      a2, 1
    call    cgi_read_post
    bnez    a0, .Lexit
    add     t0, a1, a2
    .irp    i, 0, 1, 2, 3
    lbu     a4, \i(t0)
    bnez    a4, .Lerror
    .endr
    lbu     a4, 0(a3)
    addi    a4, a4, -'0'
    bne     a4, a2, .Lerror
    li      a0, STDOUT
    li      a7, SYS_WRITE
    ecall
    bne     a0, a2, .Lerror
    mv      a0, a1
    li      a7, SYS_BRK
    ecall
    bne     a0, a1, .Lerror
    mv      a0, zero
    j       .Lexit
.Lerror:
    li      a0, 4
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
