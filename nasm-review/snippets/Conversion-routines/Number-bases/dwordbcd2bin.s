# Source: nasm-archive/snippets/Conversion-routines/Number-bases/dwordbcd2bin.asm
# description:  dwordbcd2bin: packed bcd dword to binary conversion.
.intel_syntax noprefix
.code64
.global dwordbcd2bin

.section .text
__base.text:
dwordbcd2bin:
    push rcx
    push rdx
    push r9
    push r10
    mov r9,0x3333333300000000
    mov r10,0x8888888800000000
    mov rax,rdi
    shl rax,31
    mov rcx,24
dwordbcd2bin.repeat:
    mov rdx,rax
    shr rdx,32
    shl rdx,32
    add rdx,r9
    and rdx,r10
    shr rdx,2
    sub rax,rdx
    shr rdx,1
    sub rax,rdx
    ror rax,1
    loop dwordbcd2bin.repeat
    shr rax,7
    pop r10
    pop r9
    pop rdx
    pop rcx
    ret
