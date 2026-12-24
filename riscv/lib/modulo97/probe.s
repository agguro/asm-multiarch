# =============================================================================
# Project:      asm-linux-maintenance
# File:         probe.s
# Description:  Verify modulo97 result, status and stack with both spellings.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .section .bss
    .balign 8
record:
    .skip   48                      # Method, value, 32 bytes including NUL

    .section .text
    .p2align 2
# Read complete records from a regular file. Reject bad selectors,
# short records, inconsistent status or failed output with exit 1.
    .global _start
    .type   _start, @function
_start:
    lla     s1, record
    mv      s2, sp
.Lread:
    li      a0, STDIN
    mv      a1, s1
    li      a2, 48
    li      a7, SYS_READ
    ecall
    beqz    a0, .Lexit
    li      t6, 48
    bne     a0, t6, .Lbad
    ld      t0, 0(s1)
    ld      a0, 8(s1)
    sb      zero, 47(s1)
    addi    a1, s1, 16
    andi    t1, t0, 256
    beqz    t1, .Ldispatch
    li      a1, 0                   # Invalid count must avoid a null read
    addi    t0, t0, -256
    li      t6, 1
    beq     t0, t6, .Ldispatch
    li      t6, 5
    bne     t0, t6, .Lbad
    addi    t1, a0, -1
    li      t6, 18
    bleu    t1, t6, .Lbad
.Ldispatch:
    .set    index, 0
    .irp    fn, modulo97.checkLength, modulo97.parseNumber, modulo97.calculate, modulo97.check
    li      t6, index
    bne     t0, t6, 1f
    call    \fn
    j       .Lstatus
1:
    .set    index, index+1
    .endr
    .irp    fn, Modulo97.CheckLength, Modulo97.ParseNumber, Modulo97.Calculate, Modulo97.Check
    li      t6, index
    bne     t0, t6, 1f
    call    \fn
    j       .Lstatus
1:
    .set    index, index+1
    .endr
    j       .Lbad
.Lstatus:
    li      a2, 1
    bgtu    a1, a2, .Lbad
    bne     sp, s2, .Lbad
    sd      a0, 0(s1)
    sd      a1, 8(s1)
    li      a0, STDOUT
    mv      a1, s1
    li      a2, 16
    call    write_span
    li      t6, 16
    beq     a0, t6, .Lread
.Lbad:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
