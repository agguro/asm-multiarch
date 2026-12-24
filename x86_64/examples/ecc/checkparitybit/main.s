# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Two positions for a transmitted parity bit.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    SYS_exit, 60

    .section .rodata
    .ifdef  high_bit
prefix:
    .ascii  "The parity bit is "
    .equ    prefix_len, .-prefix
negative:
    .ascii  "not "
    .equ    negative_len, .-negative
    .section .data
answer:
    .ascii  "0.\n"
    .equ    answer_len, .-answer
    .else
first:
    .ascii  "checking 01101110...\n"
    .equ    first_len, .-first
second:
    .ascii  "checking 01101111...\n"
    .equ    second_len, .-second
even_text:
    .ascii  "for parity variant EVEN: result: "
    .equ    even_text_len, .-even_text
odd_text:
    .ascii  "for parity variant ODD: result: "
    .equ    odd_text_len, .-odd_text
right:
    .ascii  "data seems ok.\n"
    .equ    right_len, .-right
wrong:
    .ascii  "data is definitely wrong.\n"
    .equ    wrong_len, .-wrong
    .endif

    .macro  output name
    leaq    \name(%rip), %rsi
    movl    $\name\()_len, %edx
    movl    $1, %edi
    call    write_span
    testq   %rax, %rax
    js      .Lerror
    .endm

    .macro  check value, variant, label
    output  \label
    movl    $\value, %edi
    movl    $\variant, %esi
    call    checkparitybit
    testl   %eax, %eax
    jz      1f
    output  right
    jmp     2f
1:
    output  wrong
2:
    .endm

    .section .text
    .global _start
    .type   _start, @function
_start:
    .ifdef  high_bit
    output  prefix
    movabsq $0xe000000000000000, %rdi
    .ifdef  odd
    movl    $1, %esi
    .else
    xorl    %esi, %esi
    .endif
    call    checkparity63
    addb    %dl, answer(%rip)
    testl   %eax, %eax
    jnz     .Lanswer
    output  negative
.Lanswer:
    output  answer
    .else
    output  first
    check   0x6e, 0, even_text
    check   0x6e, 1, odd_text
    output  second
    check   0x6f, 0, even_text
    check   0x6f, 1, odd_text
    .endif
    xorl    %edi, %edi
    jmp     .Lexit
.Lerror:
    movl    $1, %edi
.Lexit:
    movl    $SYS_exit, %eax
    syscall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
