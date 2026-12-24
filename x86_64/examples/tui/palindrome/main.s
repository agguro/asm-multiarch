# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Test command-line strings using the carry flag as a result.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# Author:       Agguro (original palindrome example)
# =============================================================================

    .equ    STDOUT, 1
    .equ    STDERR, 2
    .equ    SYS_exit, 60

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

    .macro write_text
    movl    $STDOUT, %edi
    call    print_stringz
    testq   %rax, %rax
    js      .Lerror
    .endm

# Function:     _start
# Input:        Linux process entry with zero or more command-line strings.
# Output:       Exit 0 after usage or results, 1 on output error.
# Clobbers:     Process state; r12 and r13 hold the argument cursor and count.
    .global _start
    .type   _start, @function
_start:
    .cfi_startproc
    .cfi_undefined %rip
    movq    (%rsp), %r13
    cmpq    $2, %r13
    jb      .Lhelp
    decq    %r13
    leaq    16(%rsp), %r12
.Largument:
    movq    (%r12), %rsi
    write_text
    leaq    .Lis(%rip), %rsi
    write_text
    .if     ARCHIVE
    movq    (%r12), %rsi
    call    Palindrome.check
    .else
    movq    (%r12), %rdi
    call    palindrome_check
    .endif
    jnc     .Lyes                        # Consume CF before altering flags
    leaq    .Lnot(%rip), %rsi
    write_text
.Lyes:
    leaq    .Lpalindrome(%rip), %rsi
    write_text
    addq    $8, %r12
    decq    %r13
    jnz     .Largument
    jmp     .Ldone
.Lhelp:
    .if     ARCHIVE
    movl    $STDOUT, %edi
    .else
    movl    $STDERR, %edi
    .endif
    leaq    .Lusage(%rip), %rsi
    call    print_stringz
    testq   %rax, %rax
    js      .Lerror
.Ldone:
    xorl    %edi, %edi
    jmp     .Lexit
.Lerror:
    movl    $1, %edi
.Lexit:
    movl    $SYS_exit, %eax
    syscall
    .cfi_endproc
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
