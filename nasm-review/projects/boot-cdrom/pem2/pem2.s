# Source: nasm-archive/projects/boot-cdrom/pem2/pem2.asm
.intel_syntax noprefix
# org 0
.code16
    jmp start
pemloading:
    .ascii "PEM2 loading, please wait...."
    .byte 10
    .byte 13
    .byte 0
start:
    mov si, OFFSET FLAT:pemloading
    push si
    xor si, si
    pop si
    call Print
    retf
Print:
    pusha
    mov ah, 0x0E
Print.repeat:
    lodsb
    cmp al, 0
    je Print.done
    int 0x10
    jmp Print.repeat
Print.done:
    popa
    ret
