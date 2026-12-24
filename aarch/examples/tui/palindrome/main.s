// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Test command-line strings using the carry flag as a result.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// Author:       Agguro (original palindrome example)
// =============================================================================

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
    mov     w0, #STDOUT
    bl      print_stringz
    tbnz    x0, #63, .Lerror
    .endm

    .p2align 2
// Linux entry. Test each argument independently and print its verdict.
// With no arguments show usage. A reported output failure exits 1.
    .global _start
    .type   _start, %function
_start:
    ldr     x20, [sp]
    cmp     x20, #2
    b.lo    .Lhelp
    sub     x20, x20, #1
    add     x19, sp, #16
.Largument:
    ldr     x1, [x19]
    write_text
    adr     x1, .Lis
    write_text
    .if     ARCHIVE
    ldr     x1, [x19], #8
    bl      Palindrome.check
    .else
    ldr     x0, [x19], #8
    bl      palindrome_check
    .endif
    b.cc    .Lyes                   // Read the private flag result immediately
    adr     x1, .Lnot
    write_text
.Lyes:
    adr     x1, .Lpalindrome
    write_text
    subs    x20, x20, #1
    b.ne    .Largument
    b       .Ldone
.Lhelp:
    .if     ARCHIVE
    mov     w0, #STDOUT
    .else
    mov     w0, #STDERR
    .endif
    adr     x1, .Lusage
    bl      print_stringz
    tbnz    x0, #63, .Lerror
.Ldone:
    mov     w0, #0
    b       .Lexit
.Lerror:
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
