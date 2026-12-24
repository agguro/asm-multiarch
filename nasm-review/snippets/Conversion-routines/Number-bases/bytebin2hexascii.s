# Source: nasm-archive/snippets/Conversion-routines/Number-bases/bytebin2hexascii.asm
# description: branch free conversion of a byte in rdi to ASCII in rax.
.intel_syntax noprefix
.code64
.global bytebin2hexascii
bytebin2hexascii:
    push rdx
    xor rdx,rdx
    mov rax,rdi
    and rax,0xFF
    rol ax,4
    mov dl,al
    shr ax,4
    and al,0xF0
    add ax,0x0060
    add dx,0x0060
    shr al,4
    shr dl,4
    sub al,6
    sub dl,6
    and al,0x0F
    and dl,0x0F
    sub al,ah
    sub dl,dh
    shl ah,3
    shl dh,3
    sub al,ah
    sub dl,dh
    add ah,0x18
    add dh,0x18
    shl ah,1
    shl dh,1
    or ah,al
    or dh,dl
    mov al,dh
    pop rdx
    ret
