# =============================================================================
# Project:      asm-linux-maintenance
# File:         arrays.inc
# Description:  Show indexed sums or exercise the same kernel on guarded records.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .equ    RECORD, 1024
    .equ    AT_HWCAP, 16

    .section .bss
    .balign 64
result:
    .ifdef  probe
    .skip   RECORD
    .else
    .skip   64
    .endif

    .section .text
    .p2align 2
# Linux initial stack supplies argc, argv, envp and auxiliary vector.
# Exit 77 if a required feature is absent, 1 on malformed input or I/O error.
    .global _start
    .type   _start, @function
_start:
    .ifndef quadwords
    ld      a1, 0(sp)
    addi    a2, sp, 16
    slli    a1, a1, 3
    add     a2, a2, a1
.Lenv:
    ld      a3, 0(a2)
    addi    a2, a2, 8
    bnez    a3, .Lenv
.Laux:
    ld      a3, 0(a2)
    ld      a4, 8(a2)
    addi    a2, a2, 16
    beqz    a3, .Lunsupported
    li      t6, AT_HWCAP
    bne     a3, t6, .Laux
    .ifndef dwords
    andi    a5, a4, 40              # Require F and D for promoted arguments
    li      a6, 40
    bne     a5, a6, .Lunsupported
    .endif
    .ifndef counted
    srli    a5, a4, 21
    andi    a5, a5, 1
    beqz    a5, .Lunsupported
    .endif
    .endif
    lla     s1, result
    .ifdef  probe
# Regular-file records have destination and count bytes, then three
# 320-byte slots. Check whole records so stray stores are observable.
.Lread:
    li      a0, STDIN
    mv      a1, s1
    li      a2, RECORD
    li      a7, SYS_READ
    ecall
    beqz    a0, .Lexit
    li      t6, RECORD
    bne     a0, t6, .Lbad
    lbu     a4, 0(s1)
    li      t6, 2
    bgtu    a4, t6, .Lbad
    lbu     a3, 1(s1)
    li      t6, 33
    bgtu    a3, t6, .Lbad
    addi    a1, s1, OFFSET
    li      a5, 320
    add     a2, a1, a5
    mul     a0, a4, a5
    add     a0, a0, a1
    call    kernel
    li      a0, STDOUT
    mv      a1, s1
    li      a2, RECORD
    call    write_span
    li      t6, RECORD
    beq     a0, t6, .Lread
    j       .Lbad
    .else
    lla     s2, array_a
    lla     s3, array_b
    mv      a0, s1
    mv      a1, s2
    mv      a2, s3
    li      a3, count
    call    kernel
    lla     a0, fmt_header
    call    printf
    bltz    a0, .Lbad
    li      s4, 0
.Lprint:
    lla     a0, fmt_val
    mv      a1, s4
    .ifdef  quadwords
    slli    t0, s4, 3
    add     t1, s2, t0
    ld      a2, 0(t1)
    add     t1, s3, t0
    ld      a3, 0(t1)
    add     t1, s1, t0
    ld      a4, 0(t1)
    .else
    slli    t0, s4, 2
    .ifdef  dwords
    add     t1, s1, t0
    lw      a2, 0(t1)
    .else
# LP64D variadic doubles travel in integer registers after promotion.
    .macro  promote dest, source
    add     t1, \source, t0
    flw     ft0, 0(t1)
    fcvt.d.s ft0, ft0
    fmv.x.d \dest, ft0
    .endm
    .ifdef  counted
    promote a2, s2
    promote a3, s3
    promote a4, s1
    .else
    promote a2, s1
    .endif
    .endif
    .endif
    call    printf
    bltz    a0, .Lbad
    addi    s4, s4, 1
    li      t6, count
    bltu    s4, t6, .Lprint
    .ifdef  msg_done
    lla     a0, msg_done
    call    printf
    bltz    a0, .Lbad
    .endif
    li      a0, 0
    call    fflush
    bnez    a0, .Lbad
    j       .Lexit
    .endif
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
