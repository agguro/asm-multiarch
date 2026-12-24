# Source: nasm-archive/examples/system/bootloader16/kernel.asm
# description:    This is the "kernel" file which will be loaded by the bootloader.
.intel_syntax noprefix
.code16
kernel:
    cli
    xor ax,ax
    mov ss,ax
    mov sp,0xFFFF
    sti
    cld
    mov ax,0x2000
    mov ds,ax
    mov es,ax
    mov fs,ax
    mov gs,ax
    mov si, OFFSET FLAT:welcome
    pusha
    mov ah,0x0E
kernel.repeat:
    lodsb
    and al,al
    jz kernel.done
    int 0x10
    jmp kernel.repeat
kernel.done:
    popa
kernel.loop:
    hlt
    jmp kernel.loop
welcome:
    .ascii "Kernel example by Agguro - Version 1.0.0.0"
    .byte 10
    .byte 13
    .byte 0
