# Source: nasm-archive/projects/BootCDROM/shell/shell.asm
.intel_syntax noprefix
# org 0
.code16
    jmp start
shellloading:
    .ascii "shell loading, please wait...."
    .byte 10
    .byte 13
    .byte 0
videomode:
    .short 0
start:
    mov ax, 0xA000
    mov es,ax
    mov ds,ax
    mov cx, 0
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
    mov si, OFFSET FLAT:shellloading
    push si
    xor si, si
    pop si
    call Print
    retf
Print:
    pusha
    mov si, OFFSET FLAT:shellloading
    mov bl, 0x04
    call WriteStringWithAttributeMode19
    popa
    ret
WriteStringWithAttributeMode19:
    pusha
    mov bh, 0
    mov bp, bx
    jmp WriteStringWithAttributeMode19.d
WriteStringWithAttributeMode19.a:
    cmp al, 9
    je WriteStringWithAttributeMode19.Tab
    cmp al, 13
    ja WriteStringWithAttributeMode19.b
    mov cx, 0b1101101001111111
    bt cx, ax
    jnc WriteStringWithAttributeMode19.c
WriteStringWithAttributeMode19.b:
    mov bx, bp
    mov dl, bl
    shr dl, 4
    and bl, 15
    xor bl, dl
    mov ah, 0x0E
    int 0x10
    mov ah, 0x03
    int 0x10
    dec dl
    jns WriteStringWithAttributeMode19.1
    mov dl, 39
    dec dh
WriteStringWithAttributeMode19.1:
    movzx cx, dl
    shl cx, 3
    movzx dx, dh
    shl dx, 3
    mov bx, bp
    shr bl, 4
WriteStringWithAttributeMode19.2:
    mov ah, 0x0D
    int 0x10
    xor al, bl
    mov ah, 0x0C
    int 0x10
    inc cx
    test cx, 7
    jnz WriteStringWithAttributeMode19.2
    sub cx, 8
    inc dx
    test dx, 7
    jnz WriteStringWithAttributeMode19.2
    jmp WriteStringWithAttributeMode19.d
WriteStringWithAttributeMode19.c:
    mov ah, 0x0E
    int 0x10
WriteStringWithAttributeMode19.d:
    lodsb
    test al, al
    jnz WriteStringWithAttributeMode19.a
    popa
    ret
WriteStringWithAttributeMode19.Tab:
    mov cx, 1
    mov bx, bp
    shr bl, 4
    mov ax, 0x0EDB
    int 0x10
    mov ah, 0x03
    int 0x10
    test dl, 7
    jnz WriteStringWithAttributeMode19.Tab
    jmp WriteStringWithAttributeMode19.d
