# =============================================================================
# Project:      asm-linux-maintenance
# File:         boot.s
# Description:  Agguro El Torito no-emulation loader, four 512-byte units.
# Architecture: i386 BIOS | real mode | AT&T Syntax
# =============================================================================

    .code16
    .section .text
    .global _start
_start:
    ljmp    $0, $entry
entry:
    cli
    xorw    %ax, %ax
    movw    %ax, %ds
    movw    %ax, %es
    movw    %ax, %ss
    movw    $0xfffe, %sp
    sti
    cld
    movb    %dl, drive
    testb   %dl, %dl
    jz      reboot
    movw    $0x55aa, %bx
    movb    $0x41, %ah                  # Extended disk access handshake
    int     $0x13
    jc      reboot
    cmpw    $0xaa55, %bx
    jne     reboot
    testw   $1, %cx
    jz      reboot
    movb    drive, %dl
    movw    $spec, %si
    movw    $0x4b01, %ax                # Query boot media without terminating it.
    int     $0x13
    jc      reboot
    movb    spec+2, %al
    cmpb    drive, %al
    jne     reboot
    call    load_file
    jc      reboot
    movb    drive, %dl
    ljmp    $0x70, $0
reboot:
    movw    $prompt, %si
    movw    $7, %bx
    call    print
    xorw    %ax, %ax
    int     $0x16
    int     $0x19
    hlt
prompt:
    .asciz  "Press any key to reboot...\r\n"
spec:
    .byte   19
    .zero   18
name:
    .ascii  "KERNEL.BIN"
name_end:
    .equ    destination, 0x70
    .equ    capacity, 14                # Stay below the loader at 0x7c00.
    .include "read.inc"
    .include "print.inc"
    .org    2048
    .section .note.GNU-stack,"",@progbits
