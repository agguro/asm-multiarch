# Source: nasm-archive/snippets/Conversion-routines/Number-bases/dwordbin2bcd.asm
# description:  dwordbin2bcd.packed:   Branch free dword to packed bcd conversion.
.intel_syntax noprefix
.code64
.global dwordbin2bcd.packed
.global dwordbin2bcd.unpacked

.section .text
__base.text:
dwordbin2bcd.unpacked:
    call dwordbin2bcd.packed
    push rbx
    push rcx
    mov rdx,rax
    shr rdx,32
    shl rdx,4
    ror dl,4
    rcl eax,1
    rcr eax,1
    mov rbx,rax
    shl rbx,16
    or rax,rbx
    mov rcx,0x0000FFFF0000FFFF
    and rax,rcx
    mov rbx,rax
    shl rbx,8
    or rax,rbx
    mov rcx,0x00FF00FF00FF00FF
    and rax,rcx
    mov rbx,rax
    shl rbx,4
    or rax,rbx
    mov rcx,0x0F0F0F0F0F0F0F0F
    and rax,rcx
    pop rcx
    pop rbx
    ret
dwordbin2bcd.packed:
    push rcx
    push rdx
    mov rax,rdi
    mov ecx,-1
    and rax,rcx
    mov rcx,29
    ror rax,cl
dwordbin2bcd.packed.repeat:
    push rcx
    mov rdx,rax
    mov rcx,0xFFFFFFF800000000
    and rdx,rcx
    push rdx
    mov rdx,rax
    mov rcx,0x00000007FFFFFFFF
    and rdx,rcx
    and rax,rcx
    mov rcx,0x0000000333333333
    add rdx,rcx
    mov rcx,0x0000000888888888
    and rdx,rcx
    shr rdx,3
    add rax,rdx
    shl rdx,1
    add rax,rdx
    pop rdx
    or rax,rdx
    pop rcx
    rol rax,1
    loop dwordbin2bcd.packed.repeat
    pop rdx
    pop rcx
    ret
