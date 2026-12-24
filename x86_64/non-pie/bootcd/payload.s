# =============================================================================
# Project:      asm-linux-maintenance
# File:         payload.s
# Description:  Agguro shell and three PEM far-call demonstrations.
# Architecture: i386 BIOS | real mode at 3000:0000 | AT&T Syntax
# =============================================================================

    .section .text
    .code16
    .global _start
_start:
    jmp     start
loading:
    .if     pem
    .ascii  "PEM"
    .byte   48+pem
    .else
    .ascii  "shell"
    .endif
    .asciz  " loading, please wait....\n\r"
start:
    .if     pem < 2
# Preserve the original bank experiment. SI advances continuously while
# each new destination starts at bank * 256 in the VGA window.
    movw    $0xa000, %ax
    movw    %ax, %es
    movw    %ax, %ds
    movw    $10*pem, %cx
.Lbank:
    movw    $0x4f05, %ax
    xorw    %bx, %bx
    movw    %cx, %dx
    int     $0x10
    movw    $256, %ax
    mulw    %cx
    movw    %ax, %di
    movb    $4, %dl
    pushw   %cx
    movw    $1280*13, %cx
.Lpixel:
    lodsb
    orb     %dl, %al
    stosb
    loop    .Lpixel
    popw    %cx
    incw    %cx
    cmpw    $79, %cx
    jb      .Lbank
    movw    $0x4f05, %ax
    xorw    %bx, %bx
    xorw    %dx, %dx
    int     $0x10
    movw    %cs, %ax
    movw    %ax, %es
    movw    %ax, %ds
    .endif
    movw    $loading, %si
    pushw   %si                         # Verify the separate program stack.
    xorw    %si, %si
    popw    %si
    .ifeq   pem
    movw    $4, %bx
    call    attributes
    .else
    .ifeq   pem-1
    movw    $15, %bx
    .endif
    call    print
    .endif
    lret
    .if     pem
    .include "print.inc"
    .else

# BIOS mode 19 text experiment retained in the VBE shell. Use the high
# nibble as background, XOR it into each 8 by 8 glyph after printing.
attributes:
    pusha
    movw    %bx, %bp
.Lnext_char:
    lodsb
    testb   %al, %al
    jz      .Lend
    cmpb    $9, %al
    je      .Ltab
    cmpb    $13, %al
    ja      .Lglyph
    movw    $0xda7f, %cx
    btw     %ax, %cx
    jc      .Lglyph
    movb    $14, %ah
    int     $0x10
    jmp     .Lnext_char
.Ltab:
    movw    %bp, %bx
    shrb    $4, %bl
    movw    $0xedb, %ax
    int     $0x10
    movb    $3, %ah
    int     $0x10
    testb   $7, %dl
    jnz     .Ltab
    jmp     .Lnext_char
.Lglyph:
    movw    %bp, %bx
    movb    %bl, %dl
    shrb    $4, %dl
    andb    $15, %bl
    xorb    %dl, %bl
    movb    $14, %ah
    int     $0x10
    movb    $3, %ah
    int     $0x10
    decb    %dl
    jns     .Lposition
    movb    $39, %dl
    decb    %dh
.Lposition:
    movzbw  %dl, %cx
    shlw    $3, %cx
    movzbw  %dh, %dx
    shlw    $3, %dx
    movw    %bp, %bx
    shrb    $4, %bl
.Lpaint:
    movb    $13, %ah
    int     $0x10
    xorb    %bl, %al
    movb    $12, %ah
    int     $0x10
    incw    %cx
    testw   $7, %cx
    jnz     .Lpaint
    subw    $8, %cx
    incw    %dx
    testw   $7, %dx
    jnz     .Lpaint
    jmp     .Lnext_char
.Lend:
    popa
    ret
    .endif
    .section .note.GNU-stack,"",@progbits
