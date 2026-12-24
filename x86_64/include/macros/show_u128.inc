# =============================================================================
# Project:      asm-linux-maintenance
# File:         show_u128.inc
# Description:  Show the historical two-quadword input in a selected radix.
#               The including file supplies heading, heading_size, DIGITS
#               and the private format_u128 alias for its converter.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    SAMPLE, 0x0123456789abcdef
    .equ    SYS_EXIT, 60

    .section .bss
.Ldigits:
    .skip   DIGITS
.Lnewline:
    .skip   1

    .section .text

# Function:     _start
# Input:        Linux process entry. No arguments.
# Output:       Exit 0 after writing the heading and digits, 1 on write error.
# Clobbers:     Process registers and flags. No return.
    .global _start
    .type   _start, @function
_start:
    movl    $1, %edi
    leaq    heading(%rip), %rsi
    movl    $heading_size, %edx
    call    write_span
    testq   %rax, %rax
    js      .Lfailed

    movabsq $SAMPLE, %rax
    movq    %rax, %rdx
    leaq    .Ldigits(%rip), %rdi
    call    format_u128
    movb    $10, .Lnewline(%rip)
    movq    %rdi, %rsi
    movl    $DIGITS+1, %edx
    .if DIGITS != 128
    # Keep one digit and the newline even for a zero input.
.Ltrim:
    cmpl    $2, %edx
    je      .Lprint
    cmpb    $'0', (%rsi)
    jne     .Lprint
    incq    %rsi
    decl    %edx
    jmp     .Ltrim
    .endif
.Lprint:
    movl    $1, %edi
    call    write_span
    testq   %rax, %rax
    js      .Lfailed
    xorl    %edi, %edi
    jmp     .Lexit
.Lfailed:
    movl    $1, %edi
.Lexit:
    movl    $SYS_EXIT, %eax
    syscall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
