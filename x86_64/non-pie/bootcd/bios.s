# =============================================================================
# Project:      asm-linux-maintenance
# File:         bios.s
# Description:  RAM-only El Torito, video and keyboard test services.
# Architecture: i386 BIOS | real mode | AT&T Syntax
# =============================================================================

    .code16
    .section .text
    .global _start
_start:
    xorw    %ax, %ax
    movw    %ax, %ds
    movw    $video, 0x40
    movw    $disk, 0x4c
    movw    $key, 0x58
    movw    $reset, 0x64
    movb    $0xe0, %dl
    ljmp    $0x07c0, $0
key:
    incb    %cs:0x4f4
    iret
reset:
    incb    %cs:0x4f5
    hlt
disk:
    pushw   %bp
    movw    %sp, %bp
    orw     $1, 6(%bp)
    cmpb    $0xe0, %dl
    jne     .Lfail
    cmpb    $0x41, %ah
    je      .Lextensions
    cmpw    $0x4b01, %ax
    je      .Lspec
    cmpb    $0x42, %ah
    jne     .Lfail
    cmpw    $16, (%si)
    jne     .Lfail
    cmpw    $1, 2(%si)
    jne     .Lfail
    cmpl    $28, 8(%si)
    jae     .Lfail
    pusha
    pushw   %ds
    pushw   %es
    les     4(%si), %di
    movw    8(%si), %si
    shlw    $11, %si
    movw    $0x5000, %ax
    movw    %ax, %ds
    movw    $1024, %cx
    rep movsw
    popw    %es
    popw    %ds
    popa
    incb    %cs:0x4f6
    jmp     .Lok
.Lextensions:
    movw    $0xaa55, %bx
    movw    $1, %cx
    jmp     .Lok
.Lspec:
    movb    %dl, 2(%si)
.Lok:
    andw    $-2, 6(%bp)
.Lfail:
    popw    %bp
    iret

video:
    pushw   %di
    cmpw    $0x4f02, %ax
    je      .Lmode
    cmpw    $0x4f05, %ax
    je      .Lbank
    cmpb    $14, %ah
    je      .Ltext
    cmpb    $3, %ah
    je      .Lcursor
    cmpb    $13, %ah
    je      .Lpixel
    cmpb    $12, %ah
    jne     .Lunexpected
    incw    %cs:0x4fa
    jmp     .Lreturn
.Lpixel:
    xorb    %al, %al
    jmp     .Lreturn
.Lcursor:
    movw    %cs:0x4f0, %dx
    jmp     .Lreturn
.Ltext:
    movw    %cs:0x4f0, %di
    movb    %al, %cs:0x500(%di)
    incw    %cs:0x4f0
    jmp     .Lreturn
.Lmode:
    movw    %bx, %cs:0x4f8
    jmp     .Lvbe
.Lbank:
    movw    %cs:0x4f2, %di
    movb    %dl, %cs:0x600(%di)
    incw    %cs:0x4f2
.Lvbe:
    movw    $0x4f, %ax
.Lreturn:
    popw    %di
    iret
.Lunexpected:
    hlt
    .section .note.GNU-stack,"",@progbits
