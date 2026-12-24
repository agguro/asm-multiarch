# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Echo keyboard input and report event types and signed positions.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .rodata
kind:
    .ascii  "Event Type: "
x_text:
    .ascii  " at x="
y_text:
    .ascii  " y="
newline:
    .byte   10

# Expand the historical backwards DIV loop. The largest event type has
# ten digits. Negate signed coordinates in a wider register before division.
    .macro  number
    leaq    digits+16(%rip), %rsi
    movq    %rax, %r8
    testq   %rax, %rax
    jns     1f
    negq    %rax
1:
    movl    $10, %ecx
2:
    xorl    %edx, %edx
    divq    %rcx
    addb    $48, %dl
    decq    %rsi
    movb    %dl, (%rsi)
    testq   %rax, %rax
    jne     2b
    testq   %r8, %r8
    jns     3f
    decq    %rsi
    movb    $45, (%rsi)
3:
    leaq    digits+16(%rip), %rdx
    subq    %rsi, %rdx
    movl    $1, %edi
    call    write_span
    testq   %rax, %rax
    js      .Lbroken
    .endm
    .section .bss
digits:
    .skip   16

    .macro  on_key
    output  key, 1
    .endm
    .macro  on_event
    output  kind, 12
    movl    event+12(%rip), %eax
    number
    output  x_text, 6
    movswq  event+8(%rip), %rax
    number
    output  y_text, 3
    movswq  event+10(%rip), %rax
    number
    output  newline, 1
    .endm
    .include "../gpm.inc"
