# =============================================================================
# Project:      asm-linux-maintenance
# File:         bios.s
# Description:  Test firmware for libx86emu. All transfers stay in guest RAM.
# Architecture: x86 real mode | AT&T Syntax
# =============================================================================

    .section .text
    .code16
    .global _start
_start:
    xorw    %ax, %ax
    movw    %ax, %ds
    movw    %ax, %ss
    movw    $0x7000, %sp
    movw    $print, 0x40
    movw    $disk, 0x4c
    movw    $key, 0x58
    movw    $restart, 0x64
    movb    0x4f2, %dl
    ljmp    $0x07c0, $0
key:
    incb    %cs:0x4f4
    iret
restart:
    incb    %cs:0x4f5
    hlt
print:
    pushw   %di
    movw    %cs:0x4f0, %di
    movb    %al, %cs:0x500(%di)
    incw    %cs:0x4f0
    popw    %di
    iret

# Emulate the BIOS carry result in the interrupted FLAGS word.
disk:
    pushw   %bp
    movw    %sp, %bp
    orw     $1, 6(%bp)
    cmpb    %cs:0x4f2, %dl
    jne     .Lfail
    testb   %ah, %ah
    jz      .Lreset
    cmpb    $8, %ah
    je      .Lgeometry
    cmpb    $2, %ah
    jne     .Lfail
    cmpb    $0, %cs:0x4f3
    je      .Lread
    decb    %cs:0x4f3
    jmp     .Lfail
.Lgeometry:
    movw    $0x4f12, %cx
    movb    $1, %dh
    incb    %cs:0x4f7
    jmp     .Lok
.Lreset:
    incb    %cs:0x4f6
    jmp     .Lok
.Lread:
    pusha
    pushw   %ds
    movw    %bx, %di
    movzbw  %al, %bx
    movzbw  %ch, %ax
    shlw    $1, %ax
    movzbw  %dh, %dx
    addw    %dx, %ax
    imulw   $18, %ax
    movzbw  %cl, %cx
    decw    %cx
    addw    %cx, %ax
    shlw    $9, %ax
    movw    %ax, %si
    movw    $0x3000, %ax
    movw    %ax, %ds
    movw    %bx, %cx
    shlw    $8, %cx
    rep movsw
    popw    %ds
    popa
.Lok:
    andw    $-2, 6(%bp)
.Lfail:
    popw    %bp
    iret
    .section .note.GNU-stack,"",@progbits
