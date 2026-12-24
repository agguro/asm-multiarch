# Source: nasm-archive/snippets/Conversion-routines/Number-bases/qwordbin2bcd.asm
# description: qwordbin2bcd.packed:   Branch free qword to packed bcd conversion.
.intel_syntax noprefix
.code64
.global qwordbin2bcd.packed
.global qwordbin2bcd.unpacked

.section .text
__base.text:
qwordbin2bcd.unpacked:
    call qwordbin2bcd.packed
    push rcx
    push r9
    push r10
    xor r8,r8
    shl edx,4
    ror dx,4
    shl edx,8
    ror dx,4
    ror dl,4
    mov r8,rdx
    mov rdx,rax
    shl rax,32
    shr rdx,32
    shr rax,32
    mov r9,rax
    mov r10,rdx
    shl r9,16
    shl r10,16
    or rax,r9
    or rdx,r10
    mov rcx,0x0000FFFF0000FFFF
    and rax,rcx
    and rdx,rcx
    mov r9,rax
    mov r10,rdx
    shl r9,8
    shl r10,8
    or rax,r9
    or rdx,r10
    mov rcx,0x00FF00FF00FF00FF
    and rax,rcx
    and rdx,rcx
    mov r9,rax
    mov r10,rdx
    shl r9,4
    shl r10,4
    or rax,r9
    or rdx,r10
    mov rcx,0x0F0F0F0F0F0F0F0F
    and rax,rcx
    and rdx,rcx
    pop r10
    pop r9
    pop rcx
    ret
qwordbin2bcd.packed:
    push rbx
    push rcx
    push r8
    push r9
    mov rbx,rdi
    mov rax,rdi
    mov rcx,61
    shr rax,cl
    shl rbx,3
qwordbin2bcd.packed.repeat:
    push rcx
    mov r8,rdx
    mov r9,rax
    mov rcx,0x3333333333333333
    add r8,rcx
    add r9,rcx
    mov rcx,0x8888888888888888
    and r8,rcx
    and r9,rcx
    shr r8,3
    shr r9,3
    add rax,r9
    add rdx,r8
    shl r8,1
    shl r9,1
    add rax,r9
    add rdx,r8
    pop rcx
    rcl rbx,1
    rcl rax,1
    rcl rdx,1
    loop qwordbin2bcd.packed.repeat
    pop r9
    pop r8
    pop rcx
    pop rbx
    ret
