# =============================================================================
# Project:      asm-linux-maintenance
# File:         kernel.s
# Description:  Agguro mini kernel for the shell or one PEM program.
# Architecture: i386 BIOS | real mode at 0070:0000 | AT&T Syntax
# =============================================================================

    .code16
    .section .text
    .global _start
_start:
    cli
    cld
    movw    %cs, %ax
    movw    %ax, %ds
    movw    %ax, %es
    movw    %ax, %fs
    movw    %ax, %gs
    movw    %ax, %ss
    movw    $0xfffe, %sp
    sti
    movb    %dl, drive
    movw    $0x4f02, %ax
    movw    $0x107, %bx                 # VBE 1280 by 1024, 256 colors
    int     $0x10
    .if     pem
    call    welcome
    .endif
    call    load_file
    jc      .Lmissing
    call    execute
    jmp     .Lfinish
.Lmissing:
    movw    $15, %bx
    movw    $name, %si
    call    print
    movw    $missing, %si
    call    print
    xorw    %ax, %ax
    int     $0x16
.Lfinish:
    .if     pem
    call    welcome
    .endif
.Lwait:
    hlt
    jmp     .Lwait

# Save the kernel stack in its own segment before replacing SS:SP.
# The far return restores CS, so CS can address saved_sp before DS is back.
execute:
    movw    %sp, saved_sp
    movw    $0x3000, %ax
    movw    %ax, %ds
    movw    %ax, %es
    movw    %ax, %fs
    movw    %ax, %gs
    cli
    movw    $0x7000, %ax
    movw    %ax, %ss
    movw    $0xfffe, %sp
    sti
    cld
    xorw    %ax, %ax
    xorw    %bx, %bx
    xorw    %cx, %cx
    xorw    %dx, %dx
    xorw    %si, %si
    xorw    %di, %di
    xorw    %bp, %bp
    lcall   $0x3000, $0
    cli
    movw    %cs, %ax
    movw    %ax, %ss
    movw    %cs:saved_sp, %sp
    movw    %ax, %ds
    movw    %ax, %es
    movw    %ax, %fs
    movw    %ax, %gs
    sti
    ret
saved_sp:
    .short  0
welcome:
    movw    $message, %si
    movw    $15, %bx
    jmp     print
message:
    .asciz  "Mini Kernel example by Agguro - Version 1.0.0 Beta\n\r"
missing:
    .asciz  " not found.\n\rpress any key to continue...\n\r"
name:
    .if     pem
    .ascii  "PEM"
    .byte   48+pem
    .ascii  ".BIN"
    .else
    .ascii  "SHELL.BIN"
    .endif
name_end:
    .byte   0
    .equ    destination, 0x3000
    .equ    capacity, 31
    .include "read.inc"
    .include "print.inc"
    .section .note.GNU-stack,"",@progbits
