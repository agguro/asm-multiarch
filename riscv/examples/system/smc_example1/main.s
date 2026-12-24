# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Karsten Scheibler, 2004-AUG-09. AMD64 by agguro, 2023-OCT-21.
# Description:  Compare a PC-relative greeting with a pointer literal.
# Architecture: RISC-V 64 | RV64GC Linux process entry
# Source:       https://asm.sourceforge.net/articles/smc.html
# =============================================================================

    .include "page.inc"
    .section .rodata
first:
    .ascii  "Hello World!\n"
    .equ    FIRST_LEN, .-first
    .balign 8
second:
    .ascii  "This code was modified!\n"
    .equ    SECOND_LEN, .-second
failure:
    .ascii  "syscall mprotect error\n"
    .equ    FAILURE_LEN, .-failure

    .section .text
    .p2align 3

# No inputs. Write once in place. Replace the first three instructions
# of the duplicate and append a return. s1 retains the private base.
# Exit zero after the second greeting or one on mprotect failure.
    .global _start
    .type   _start, @function
_start:
    lla     a1, first
    li      a2, FIRST_LEN
    li      a0, STDOUT
    li      a7, SYS_WRITE
    ecall
.Lend:
    lla     s1, page
    lla     a3, _start
    ld      a4, 0(a3)
    ld      a5, 8(a3)
    ld      a6, 16(a3)
    sd      a4, 0(s1)
    sd      a5, 8(s1)
    sd      a6, 16(s1)
    lla     a3, .Lreturn
    lw      a4, 0(a3)
    sw      a4, 24(s1)
    lla     a3, .Lreplacement
    ld      a4, 0(a3)
    lw      a5, 8(a3)
    sd      a4, 0(s1)
    sw      a5, 8(s1)
    lla     a3, second
    .ifdef  LITERAL
    sd      a3, 32(s1)
    .else
    ld      a4, 0(a3)
    ld      a5, 8(a3)
    ld      a6, 16(a3)
    sd      a4, 32(s1)
    sd      a5, 40(s1)
    sd      a6, 48(s1)
    .endif
    protect READ_EXEC
    jalr    s1
    finish
.Lreturn:
    ret
    .balign 8
.Lreplacement:
    auipc   a1, 0
    .ifdef  LITERAL
    ld      a1, 32(a1)              # Aligned pointer after RET and padding
    .else
    addi    a1, a1, 32              # Inline text at the same offset
    .endif
    li      a2, SECOND_LEN
    .if     (.Lend-_start != 24) || (SECOND_LEN != 24)
    .error  "Check fixed instruction and message sizes"
    .endif
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
