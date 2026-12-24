# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Derived From: Brian Hammond's connect.c, 2/9/96, via the NASM example.
# Source:       nasm-archive/examples/X11/x11info.asm
# Description:  Report the selected display, screen geometry and root depth.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "macros/xlib.inc"
    .section .rodata
.Lreport:
    .ascii  "The display is %s\nWidth : %d\nHeight : %d\n"
    .asciz  "Connection number is %d\n"
.Lmono:
    .asciz  "You live in prehistoric times\n"
.Lcolor:
    .asciz  "You have got a coloured monitor with depth of %d\n"

    .section .text

# Function:     _start
# Input:        DISPLAY from the process environment.
# Output:       Report on stdout and exit 0 or exit 1 if opening fails.
# Clobbers:     Process registers and flags. No return. r12 = Display *,
#               r13 = Screen * until XCloseDisplay invalidates both.
    .global _start
    .type   _start, @function
_start:
    xorl    %edi, %edi
    call    XOpenDisplay@PLT
    testq   %rax, %rax
    jz      .Lunavailable
    movq    %rax, %r12
    xlib_default_screen
    movq    %rax, %r13

    # XDisplayName expects a string or NULL. Use the same environment
    # lookup as XOpenDisplay instead of interpreting Display bytes as text.
    xorl    %edi, %edi
    call    XDisplayName@PLT
    movq    %rax, %rsi
    leaq    .Lreport(%rip), %rdi
    movl    SCREEN_WIDTH(%r13), %edx
    movl    SCREEN_HEIGHT(%r13), %ecx
    movl    DISPLAY_FD(%r12), %r8d
    xorl    %eax, %eax                  # No vector arguments to printf
    call    printf@PLT
    movl    SCREEN_DEPTH(%r13), %edi
    call    print_depth
    movq    %r12, %rdi
    call    XCloseDisplay@PLT
    xorl    %edi, %edi
    call    exit@PLT
.Lunavailable:
    movl    $1, %edi
    call    exit@PLT
    .size   _start, .-_start

# Function:     print_depth
# Input:        edi = screen root depth in bits.
# Output:       Print the historical message. Return the stdio result in eax.
# Clobbers:     Volatile registers and flags.
    .type   print_depth, @function
print_depth:
    cmpl    $1, %edi
    jne     .Lcolored
    leaq    .Lmono(%rip), %rdi          # Preserve the extra newline from puts
    jmp     puts@PLT
.Lcolored:
    movl    %edi, %esi
    leaq    .Lcolor(%rip), %rdi
    xorl    %eax, %eax
    jmp     printf@PLT
    .size   print_depth, .-print_depth

    .section .note.GNU-stack,"",@progbits
