# Source: nasm-archive/snippets/Conversion-routines/Number-bases/qwordbcd2bin.asm
# description:  qwordbcd2bin: packed bcd qword to binary conversion.
.intel_syntax noprefix
.code64
.global qwordbcd2bin

.section .text
__base.text:
qwordbcd2bin:
    push rdx
    push rcx
    push r8
    push r9
    push r10
    mov rax,rdi
    mov rcx,51
    mov r9,0x3333333333333333
    mov r10,0x8888888888888888
qwordbcd2bin.repeat:
    rcr rax,1
    rcr r8,1
    mov rdx,rax
    add rdx,r9
    and rdx,r10
    shr rdx,2
    sub rax,rdx
    shr rdx,1
    sub rax,rdx
    loop qwordbcd2bin.repeat
    rcr rax,1
    rcr r8,1
    rcr rax,1
    rcr r8,1
    rcr rax,1
    rcr r8,1
    mov rax,r8
    shr rax,10
    pop r10
    pop r9
    pop r8
    pop rcx
    pop rdx
    ret
