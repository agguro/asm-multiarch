# =============================================================================
# Project:      asm-linux-maintenance
# File:         case_probe.s
# Description:  Invoke one case routine on guarded records before a protected page.
# Memory Layout:
#   Each 16-byte header contains offset and span size. Payloads begin with
#   64 guard bytes, followed by a terminated string and optional tail guards.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .equ    SYS_MPROTECT, 226
    .equ    REGION, 65536
    .equ    AT_HWCAP, 16

    .section .bss
    .balign REGION
buffer:
    .skip   REGION
guard:
    .skip   REGION

    .section .rodata
    .balign 4
methods:
    .word   toupper - methods
    .word   toupper_gpr - methods
    .word   toupper_xmm - methods
    .word   toupper_ymm - methods
    .word   toupper_zmm - methods
    .word   tolower - methods
    .word   tolower_gpr - methods
    .word   tolower_xmm - methods
    .word   tolower_ymm - methods
    .word   tolower_zmm - methods
    .word   switchcase - methods
    .word   switchcase_gpr - methods
    .word   switchcase_xmm - methods
    .word   switchcase_ymm - methods
    .word   switchcase_zmm - methods
    .word   switchcase_branch - methods
methods_end:

    .section .text
    .p2align 2
# Read a method index and record count. Return all transformed spans.
# Exit 77 if a vector routine lacks V, 1 on invalid input, I/O,
# failed protection or an unexpected return pointer or register change.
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
    ld      s9, 8(t1)
    addi    t1, t1, 16
    beqz    t0, .Lbad
    li      t6, AT_HWCAP
    bne     t0, t6, .Laux
    lla     a0, guard
    li      a1, REGION
    li      a2, 0
    li      a7, SYS_MPROTECT
    ecall
    bnez    a0, .Lbad

    addi    sp, sp, -128
    li      a0, STDIN
    mv      a1, sp
    li      a2, 16
    call    read_exact
    bnez    a0, .Lbad
    ld      s1, 0(sp)
    ld      s2, 8(sp)
    lla     t6, methods_end
    lla     s3, methods
    sub     t6, t6, s3
    srli    t6, t6, 2
    bgeu    s1, t6, .Lbad
    beqz    s2, .Lbad
    slli    t0, s1, 2
    add     t0, t0, s3
    lw      t0, 0(t0)
    add     s3, s3, t0
    li      t0, 5
    remu    s4, s1, t0          # Legacy indices 0, 5, 10. Branch is 15.
    li      t6, 2
    bltu    s4, t6, .Lrecord
    srli    t0, s9, 21
    andi    t0, t0, 1
    beqz    t0, .Lunsupported
.Lrecord:
    li      a0, STDIN
    mv      a1, sp
    li      a2, 16
    call    read_exact
    bnez    a0, .Lbad
    ld      s5, 0(sp)
    ld      s6, 8(sp)
    li      t6, 65
    bltu    s6, t6, .Lbad
    add     t0, s5, s6
    bltu    t0, s5, .Lbad
    li      t6, REGION
    bgtu    t0, t6, .Lbad
    lla     t0, buffer
    add     s5, t0, s5
    li      a0, STDIN
    mv      a1, s5
    mv      a2, s6
    call    read_exact
    bnez    a0, .Lbad
    addi    s7, s5, 64
    mv      s8, sp
    li      s10, 28
    li      s11, 29
    sd      s1, 16(sp)
    sd      s2, 24(sp)
    sd      s3, 32(sp)
    sd      s4, 40(sp)
    sd      s5, 48(sp)
    sd      s6, 56(sp)
    sd      s7, 64(sp)
    sd      s8, 72(sp)
    sd      s9, 80(sp)
    sd      s10, 88(sp)
    sd      s11, 96(sp)
    li      s0, 42
    sd      s0, 104(sp)
    mv      a0, s7
    li      a1, 1
    li      a2, 2
    li      a3, 3
    jalr    s3
    bne     sp, s8, .Lbad
    bne     a0, s7, .Lbad
    addi    t0, sp, 16
    .irp    reg, s1, s2, s3, s4, s5, s6, s7, s8, s9, s10, s11, s0
    ld      t1, 0(t0)
    addi    t0, t0, 8
    bne     \reg, t1, .Lbad
    .endr
    bnez    s4, .Loutput
    li      t6, 15
    beq     s1, t6, .Loutput
    li      t6, 1
    bne     a1, t6, .Lbad
    li      t6, 2
    bne     a2, t6, .Lbad
    li      t6, 3
    bne     a3, t6, .Lbad
.Loutput:
    li      a0, STDOUT
    mv      a1, s5
    mv      a2, s6
    call    write_span
    bne     a0, s6, .Lbad
    addi    s2, s2, -1
    bne     s2, zero, .Lrecord
    li      a0, 0
    j       .Lexit
.Lunsupported:
    li      a0, 77
    j       .Lexit
.Lbad:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
