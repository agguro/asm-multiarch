# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Report guest ISA letters advertised by Linux AT_HWCAP.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .equ    AT_HWCAP, 16
    .section .rodata
unavailable:
    .ascii  "CPU identification is unavailable\n"
unavailable_end:
letters:
    .ascii  "IMAFDCV"
letters_end:
    .if     ARCHIVE
    .section .data
    .endif
prefix:
    .ascii  "Linux reports RV64"
prefix_end:
    .if     !ARCHIVE
    .section .bss
    .endif
identifier:
    .skip   8                       # Up to seven letters followed by LF
    .if     !ARCHIVE
    .section .rodata
suffix:
    .byte   10
suffix_end:
    .endif

    .section .text
    .macro  emit name, end
    li      a0, STDOUT
    lla     a1, \name
    lla     a2, \end
    sub     a2, a2, a1
    call    write_span
    bltz    a0, .Lerror
    .endm
    .p2align 2
# Walk the Linux initial stack past argv and envp. Exit 1 for a
# missing base integer capability or a failed write, otherwise zero.
    .global _start
    .type   _start, @function
_start:
    ld      t0, 0(sp)
    slli    t0, t0, 3
    add     t1, sp, t0
    addi    t1, t1, 16
.Lenv:
    ld      t0, 0(t1)
    addi    t1, t1, 8
    bnez    t0, .Lenv
.Laux:
    ld      t0, 0(t1)
    ld      t2, 8(t1)
    addi    t1, t1, 16
    beqz    t0, .Lmissing
    li      t3, AT_HWCAP
    bne     t0, t3, .Laux
    .ifdef  MASK_CPUID
    andi    t2, t2, -257            # Fixture clears I (bit eight)
    .endif
    andi    t0, t2, 256
    beqz    t0, .Lmissing

# Linux assigns bit zero to A. Visit the letters in ISA string order.
    lla     t0, letters
    lla     t1, letters_end
    lla     s1, identifier
.Lletter:
    lbu     a0, 0(t0)
    addi    t0, t0, 1
    addi    t3, a0, -65
    .if     ARCHIVE
    srl     t4, t2, t3
    andi    t4, t4, 1
    .else
    li      t4, 1
    sll     t4, t4, t3
    and     t4, t2, t4
    .endif
    beqz    t4, .Lnext
    sb      a0, 0(s1)
    addi    s1, s1, 1
.Lnext:
    bltu    t0, t1, .Lletter
    .if     ARCHIVE
    li      t0, 10
    sb      t0, 0(s1)
    addi    s1, s1, 1
    lla     a1, prefix
    .else
    emit    prefix, prefix_end
    lla     a1, identifier
    .endif
    sub     a2, s1, a1
    li      a0, STDOUT
    call    write_span
    bltz    a0, .Lerror
    .if     !ARCHIVE
    emit    suffix, suffix_end
    .endif
    li      a0, 0
    j       .Lexit
.Lmissing:
    emit    unavailable, unavailable_end
.Lerror:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
