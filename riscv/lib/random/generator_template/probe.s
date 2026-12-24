# =============================================================================
# Project:      asm-linux-maintenance
# File:         probe.s
# Description:  Return four typed samples and the direct hook output.
# Architecture: RISC-V 64 | Linux RV64GC LP64D with FP
# =============================================================================

    .include "linux.inc"
    .section .bss
    .balign 8
record:
    .skip   48                      # Seed, hook and four result slots
    .section .text
    .p2align 2
# Read 16-byte regular-file records. Exit 77 if the D extension is absent,
# one on short records or failed output, zero on clean EOF.
    .global _start
    .type   _start, @function
_start:
    ld      t0, 0(sp)
    addi    t1, sp, 16
    slli    t0, t0, 3
    add     t1, t1, t0
.Lenv:
    ld      t0, 0(t1)
    addi    t1, t1, 8
    bnez    t0, .Lenv
.Laux:
    ld      t0, 0(t1)
    ld      t2, 8(t1)
    addi    t1, t1, 16
    beqz    t0, .Lunsupported
    li      t6, 16
    bne     t0, t6, .Laux
    andi    t2, t2, 8
    beqz    t2, .Lunsupported
    lla     s1, record
.Lread:
    li      a0, STDIN
    mv      a1, s1
    li      a2, 16
    li      a7, SYS_READ
    ecall
    beqz    a0, .Lexit
    li      t6, 16
    bne     a0, t6, .Lbad
    ld      a0, 0(s1)
    call    init_entropy
    sd      a0, 0(s1)
    .ifdef  external_hook
    ld      a0, 8(s1)
    call    set_word
    .endif
    call    _do_math
    sd      a0, 8(s1)
    call    get_random_int64
    sd      a0, 16(s1)
    call    get_random_int32
    sd      a0, 24(s1)
    call    get_random_float32
    fsw     fa0, 32(s1)
    call    get_random_float64
    fsd     fa0, 40(s1)
    li      a0, STDOUT
    mv      a1, s1
    li      a2, 48
    call    write_span
    li      t6, 48
    beq     a0, t6, .Lread
.Lbad:
    li      a0, 1
    j       .Lexit
.Lunsupported:
    li      a0, 77
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
