# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Test command-line strings using t6 as a result.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# Author:       Agguro (original palindrome example)
# =============================================================================

    .include "linux.inc"
    .equ    STDERR, 2

    .section .rodata
.Lusage:
    .if     ARCHIVE
    .asciz  "Palindrome by Agguro.\nusage: palindrome string1 string2 ...\n"
    .else
    .asciz  "Palindrome by agguro.\nusage: palindrome string1 ...\n"
    .endif
.Lis:
    .asciz  " is "
.Lnot:
    .asciz  "not "
.Lpalindrome:
    .asciz  "a palindrome.\n"

    .section .text

    .macro  write_text
    li      a0, STDOUT
    call    print_stringz
    bltz    a0, .Lerror
    .endm

    .p2align 2
# Linux entry. Test each argument independently and print its verdict.
# With no arguments show usage. A reported output failure exits 1.
    .global _start
    .type   _start, @function
_start:
    ld      s2, 0(sp)
    li      t6, 2
    bltu    s2, t6, .Lhelp
    addi    s2, s2, -1
    addi    s1, sp, 16
.Largument:
    ld      a1, 0(s1)
    write_text
    lla     a1, .Lis
    write_text
    .if     ARCHIVE
    ld      a1, 0(s1)
    addi    s1, s1, 8
    call    Palindrome.check
    .else
    ld      a0, 0(s1)
    addi    s1, s1, 8
    call    palindrome_check
    .endif
    beqz    t6, .Lyes                   # Read the private flag result immediately
    lla     a1, .Lnot
    write_text
.Lyes:
    lla     a1, .Lpalindrome
    write_text
    addi    s2, s2, -1
    bne     s2, zero, .Largument
    j       .Ldone
.Lhelp:
    .if     ARCHIVE
    li      a0, STDOUT
    .else
    li      a0, STDERR
    .endif
    lla     a1, .Lusage
    call    print_stringz
    bltz    a0, .Lerror
.Ldone:
    li      a0, 0
    j       .Lexit
.Lerror:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
