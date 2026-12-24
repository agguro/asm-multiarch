# =============================================================================
# Project:      asm-linux-maintenance
# File:         provider_probe.s
# Description:  Check preserved registers and emit seeded provider results.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .section .bss
    .balign 8
record:
    .skip   16                      # Seed and number of draws
result:
    .skip   8
    .section .text
    .p2align 2
# Feed fixed-size regular-file records. Return the initial seed result
# followed by each sample. Exit one for malformed input or ABI failure.
    .global _start
    .type   _start, @function
_start:
    .irp    reg, s0,s1,s2,s3,s4,s5,s6,s7,s8,s9,s10,s11
    li      \reg, 0x1234567887654321
    .endr
    li      a0, 42
    call    init_entropy
    call    get_random_number
    li      t0, 0x1234567887654321
    .irp    reg, s0,s1,s2,s3,s4,s5,s6,s7,s8,s9,s10,s11
    bne     \reg, t0, .Lbad
    .endr
    lla     s1, record
    lla     s2, result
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
    ld      s3, 8(s1)
    li      t6, 1024
    bgtu    s3, t6, .Lbad
    call    init_entropy
    j       .Lwrite
.Ldraw:
    call    get_random_number
    .ifdef  constant_provider
    andi    t0, s3, 1
    beqz    t0, .Lwrite
    slli    a0, a0, 32
    srli    a0, a0, 32              # Alternate quadword and dword reads
    .endif
.Lwrite:
    sd      a0, 0(s2)
    li      a0, STDOUT
    mv      a1, s2
    li      a2, 8
    call    write_span
    li      t6, 8
    bne     a0, t6, .Lbad
    beqz    s3, .Lread
    addi    s3, s3, -1
    j       .Ldraw
.Lbad:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
