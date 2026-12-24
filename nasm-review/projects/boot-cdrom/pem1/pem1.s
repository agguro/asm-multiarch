# Source: nasm-archive/projects/boot-cdrom/pem1/pem1.asm
.intel_syntax noprefix
# org 0
.code16
    jmp start
pemloading:
    .ascii "PEM1 loading, please wait...."
    .byte 10
    .byte 13
    .byte 0
videomode:
    .short 0
start:
    mov ax, 0xA000
    mov es,ax
    mov ds,ax
    mov cx, 10
nextbank:
    mov ax, 0x4F05
    mov bx, 0
    mov dx, cx
    int 0x10
    mov ax, 256
    mov bx, cx
    mul bx
    mov di, ax
    mov dl, 0b00000100
    push cx
    mov cx, 1280*13
    push cx
repeat:
    pop cx
    lodsb
    or al, dl
    stosb
    dec cx
    and cx, cx
    push cx
    jnz repeat
    pop cx
    pop cx
    inc cx
    cmp cx, 79
    jne nextbank
    mov ax, 0x4F05
    mov bx, 0
    mov dx, 0
    int 0x10
    mov ax, cs
    mov es, ax
    mov ds, ax
    mov si, OFFSET FLAT:pemloading
    push si
    xor si, si
    pop si
    call Print
    retf
Print:
    pusha
    mov ah, 0x0E
    mov bx, 0x000F
Print.repeat:
    lodsb
    cmp al, 0
    je Print.done
    int 0x10
    jmp Print.repeat
Print.done:
    popa
    ret
