# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Karsten Scheibler, 2004-AUG-09 (original)
# Description:  Remove four increments and replace the second visit with exit.
# Architecture: RISC-V 64 | RV64GC Linux process entry
# Source:       https://asm.sourceforge.net/articles/smc.html
# =============================================================================

    .equ    INITIAL, 0
    .include "counter.inc"
    .section .rodata
notice:
    .ascii  "No endless loop here!\n"
    .equ    NOTICE_LEN, .-notice

    .section .text
    .p2align 2

# No inputs. Print 04 and one notice. All editing takes place from
# the original RX text. A rejected permission change exits one.
    .global _start
    .type   _start, @function
_start:
    prepare_counter
    lla     a3, padding
    lw      a4, 0(a3)
    sw      a4, 4(s2)
    sw      a4, 8(s2)
    sw      a4, 12(s2)
    sw      a4, 16(s2)
    addi    s3, s2, 40              # Place the notice after the counter.
    lla     a3, .Lnotice
    ld      a4, 0(a3)
    ld      a5, 8(a3)
    sd      a4, 0(s3)
    sd      a5, 8(s3)
    protect READ_EXEC
    lla     s1, .Lresult
    jr      s2
.Lresult:
    observe
    lla     a1, notice
    li      a0, STDOUT
    jalr    s3
    protect READ_WRITE
    lla     a3, .Lstop
    ld      a4, 0(a3)
    ld      a5, 8(a3)
    sd      a4, 0(s3)
    sd      a5, 8(s3)
    protect READ_EXEC
    jr      s3
    finish
    .balign 8
.Lnotice:
    li      a2, NOTICE_LEN
    li      a7, SYS_WRITE
    ecall
    ret
.Lstop:
    li      a0, 0
    li      a7, SYS_EXIT
    ecall
    nop
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
