# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Source:       nasm-archive/examples/X11/x11hello.asm
# Description:  Read Xlib screen fields, draw on Expose and quit on KeyPress.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    SYS_exit, 60
    .equ    EXPOSURE_MASK, 1 << 15
    .equ    KEY_PRESS_MASK, 1
    .equ    EXPOSE, 12
    .equ    KEY_PRESS, 2

    .include "macros/xlib.inc"
    .equ    EVENT_SIZE, 24 * 8          # XEvent includes long pad[24]

    .section .rodata
.Lmessage:
    .ascii  "Hello, World!"
    .equ    LENGTH, .-.Lmessage
.Ltitle:
    .asciz  "X11 Hello"

    .section .text

# Function:     _start
# Input:        DISPLAY from the process environment.
# Output:       Exit 0 on key press or 1 if the display cannot be opened.
# Clobbers:     Process registers and flags. No return. r12 = display,
#               r13 = window, r14 = borrowed graphics context.
    .global _start
    .type   _start, @function
_start:
    xorl    %edi, %edi
    call    XOpenDisplay@PLT
    testq   %rax, %rax
    jz      .Lunavailable
    movq    %rax, %r12

    xlib_default_screen
    movq    SCREEN_DEFAULT_GC(%rax), %r14

    # Align the call before pushing background, border and border width.
    subq    $8, %rsp
    pushq   SCREEN_WHITE(%rax)
    pushq   SCREEN_BLACK(%rax)
    pushq   $1
    movq    %r12, %rdi
    movq    SCREEN_ROOT(%rax), %rsi
    movl    $10, %edx
    movl    $10, %ecx
    movl    $100, %r8d
    movl    $100, %r9d
    call    XCreateSimpleWindow@PLT
    addq    $32, %rsp
    movq    %rax, %r13
    movq    %r12, %rdi
    movq    %r13, %rsi
    leaq    .Ltitle(%rip), %rdx
    call    XStoreName@PLT
    movq    %r12, %rdi
    movq    %r13, %rsi
    movl    $(EXPOSURE_MASK|KEY_PRESS_MASK), %edx
    call    XSelectInput@PLT
    movq    %r12, %rdi
    movq    %r13, %rsi
    call    XMapWindow@PLT

    subq    $EVENT_SIZE, %rsp
.Lnext:
    movq    %r12, %rdi
    movq    %rsp, %rsi
    call    XNextEvent@PLT
    cmpl    $KEY_PRESS, (%rsp)
    je      .Lclose
    cmpl    $EXPOSE, (%rsp)
    jne     .Lnext

    # Both drawing calls have seven arguments. Reuse a padded stack
    # slot for rectangle height and then the explicit byte count.
    subq    $16, %rsp
    movq    $10, (%rsp)
    movq    %r12, %rdi
    movq    %r13, %rsi
    movq    %r14, %rdx
    movl    $20, %ecx
    movl    $20, %r8d
    movl    $10, %r9d
    call    XFillRectangle@PLT
    movq    $LENGTH, (%rsp)
    movq    %r12, %rdi
    movq    %r13, %rsi
    movq    %r14, %rdx
    movl    $10, %ecx
    movl    $50, %r8d
    leaq    .Lmessage(%rip), %r9
    call    XDrawString@PLT
    addq    $16, %rsp
    jmp     .Lnext

.Lclose:
    movq    %r12, %rdi
    call    XCloseDisplay@PLT
    xorl    %edi, %edi
    jmp     .Lexit
.Lunavailable:
    movl    $1, %edi
.Lexit:
    movl    $SYS_exit, %eax
    syscall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
