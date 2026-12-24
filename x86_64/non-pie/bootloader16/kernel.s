# =============================================================================
# Project:      asm-linux-maintenance
# File:         kernel.s
# Description:  Display Agguro's greeting and wait for interrupts.
# Architecture: x86 BIOS | real mode at 2000:0000 | AT&T Syntax
# =============================================================================

    .code16
    .section .text
    .global _start
_start:
    cli
    xorw    %ax, %ax
    movw    %ax, %ss
    movw    $0xffff, %sp
    sti
    cld
    movw    $0x2000, %ax
    movw    %ax, %ds
    movw    %ax, %es
    movw    %ax, %fs
    movw    %ax, %gs
    movw    $welcome, %si
    pusha
    xorw    %bx, %bx
    movb    $14, %ah
.Lprint:
    lodsb
    testb   %al, %al
    jz      .Ldone
    int     $0x10
    jmp     .Lprint
.Ldone:
    popa
.Lwait:
    hlt
    jmp     .Lwait
welcome:
    .asciz  "Kernel example by Agguro - Version 1.0.0.0\n\r"
    .section .note.GNU-stack,"",@progbits
