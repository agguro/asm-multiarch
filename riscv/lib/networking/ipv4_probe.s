# =============================================================================
# Project:      asm-linux-maintenance
# File:         ipv4_probe.s
# Description:  Compare both parser spellings and inverse rotations.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .section .bss
    .balign 8
record:
    .skip   32                      # 16 input bytes and two result words
    .section .text
    .p2align 2
# Echo each complete 16-byte regular-file input with its result.
# Exit one for short records, failed output or disagreeing aliases.
    .global _start
    .type   _start, @function
_start:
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
    mv      a0, s1
    call    ipv4_parse
    mv      s2, a0
    mv      a0, s1
    call    IP2Hex
    bne     a0, s2, .Lbad
    call    ipv4_reverse
    mv      s3, a0
    call    ntohd
    slli    t0, s2, 32
    srli    t0, t0, 32
    bne     a0, t0, .Lbad
    call    htond
    bne     a0, s3, .Lbad
    sd      s2, 16(s1)
    sd      s3, 24(s1)
    li      a0, STDOUT
    mv      a1, s1
    li      a2, 32
    call    write_span
    li      t6, 32
    beq     a0, t6, .Lread
.Lbad:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
