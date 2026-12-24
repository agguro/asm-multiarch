# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Adolfo Aguas Guerreiro (agguro), original subtree
# Description:  Inspect the initial argument vector with two count conventions.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .equ    DIGITS, 20
    .section .rodata
count:
    .asciz  "argc        : "
program:
    .asciz  "\nProgramname : "
args:
    .asciz  "\nargv[]      : "
space:
    .asciz  " "
newline:
    .asciz  "\n"

    .section .bss
digits:
    .skip   DIGITS+1                # Keep a trailing zero for byte writes

    .section .text
    .p2align 2
# Emit the string at a1. The archive writes individual bytes, while
# the subtree measures the string once and writes a span.
    .macro  emit
    .ifdef  archive
    mv      s3, a1
.Lbyte\@:
    lbu     a0, 0(s3)
    beqz    a0, .Ldone\@
    li      a0, STDOUT
    mv      a1, s3
    li      a2, 1
    call    write_span
    bltz    a0, .Lerror
    addi    s3, s3, 1
    j       .Lbyte\@
.Ldone\@:
    .else
    li      a0, STDOUT
    call    print_stringz
    bltz    a0, .Lerror
    .endif
    .endm

# Linux entry. Read argc and advance a separate argv cursor so that
# sp remains aligned across calls. Exit 1 for an output error.
    .global _start
    .type   _start, @function
_start:
    ld      s1, 0(sp)
    addi    s2, sp, 8
    lla     a1, count
    emit
    mv      a0, s1
    .ifdef  archive
    snez    a2, a0
    sub     a0, a0, a2              # Exclude the program name if present
    lla     a1, digits+DIGITS
    li      a2, 10
.Ldigit:
    divu    a3, a0, a2
    remu    a4, a0, a2
    addi    a4, a4, '0'
    addi    a1, a1, -1
    sb      a4, 0(a1)
    mv      a0, a3
    bnez    a0, .Ldigit
    emit
    .else
    lla     a1, digits
    li      a2, DIGITS
    call    u64toa
    bnez    a0, .Lerror
    li      a0, STDOUT
    call    write_span
    bltz    a0, .Lerror
    .endif
    lla     a1, program
    emit
    beqz    s1, .Largs
    ld      a1, 0(s2)
    addi    s2, s2, 8
    emit
.Largs:
    lla     a1, args
    emit
.Lnext:
    ld      a1, 0(s2)
    addi    s2, s2, 8
    beqz    a1, .Lfinish            # Empty strings still have a pointer
    emit
    .ifdef  archive
    ld      a1, 0(s2)
    beqz    a1, .Lfinish
    .endif
    lla     a1, space
    emit
    j       .Lnext
.Lfinish:
    lla     a1, newline
    emit
    li      a0, 0
    j       .Lexit
.Lerror:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
