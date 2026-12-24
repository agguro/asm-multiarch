# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Two independent bit objects with change, set and reset events.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "oop/bit.inc"
    .equ    SYS_exit, 60

    .section .data
    bit_object a
    bit_object b

    .section .rodata
changed:
    .ascii  "bit a has changed - "
    .equ    changed_len, .-changed
set_text:
    .ascii  "bit a is set\n"
    .equ    set_text_len, .-set_text
reset_text:
    .ascii  "bit a is reset\n"
    .equ    reset_text_len, .-reset_text
changed_b:
    .ascii  "bit b has changed - "
set_b:
    .ascii  "bit b is set\n"
reset_b:
    .ascii  "bit b is reset\n"

    .section .text
    .global _start
    .type   _start, @function
_start:
    .irp    obj, a, b
    bit_bind \obj, on_changed, notify_changed
    bit_bind \obj, on_set, notify_set
    bit_bind \obj, on_reset, notify_reset
    .endr

    bit_call a, bit_set
    jnc     .Lerror
    bit_call a, bit_invert
    jnc     .Lerror
    bit_call a, bit_reset
    jc      .Lerror
    bit_call a, bit_invert
    jnc     .Lerror
    bit_call a, bit_get
    cmpb    $1, %dl
    jne     .Lerror
    movb    $1, %dl
    bit_call a, bit_load
    jc      .Lerror

    bit_call b, bit_set
    jnc     .Lerror
    bit_call b, bit_reset
    jnc     .Lerror
    bit_call b, bit_invert
    jnc     .Lerror
    bit_call b, bit_invert
    jnc     .Lerror
    bit_call b, bit_get
    testb   %dl, %dl
    jne     .Lerror
    movb    $0, %dl
    bit_call b, bit_load
    jc      .Lerror
    xorl    %edi, %edi
    jmp     .Lexit
.Lerror:
    movl    $1, %edi
.Lexit:
    movl    $SYS_exit, %eax
    syscall
    .size   _start, .-_start

# Function:     notify_changed, notify_set, notify_reset
# Input:        rdi = bit instance. Select the corresponding message.
# Output:       Write one event to stdout. Exit 1 on error.
# Clobbers:     SysV caller-saved registers and flags.
    .macro  notify event, left, right
    .type   \event, @function
    .set    \event, .
    leaq    \left(%rip), %rsi
    leaq    \right(%rip), %rax
    leaq    b(%rip), %rcx
    cmpq    %rcx, %rdi
    cmoveq  %rax, %rsi
    movl    $\left\()_len, %edx
    jmp     .Lmessage
    .size   \event, .-\event
    .endm

    notify  notify_changed, changed, changed_b
    notify  notify_set, set_text, set_b
    notify  notify_reset, reset_text, reset_b
.Lmessage:
    subq    $8, %rsp
    movl    $1, %edi
    call    write_span
    addq    $8, %rsp
    testq   %rax, %rax
    js      .Lerror
    ret

    .section .note.GNU-stack,"",@progbits
