# Source: nasm-archive/projects/Easter/easter.asm
# description: calculates the Easter day and month of a given yearwith the method of Gauss.
.intel_syntax noprefix
.code64
.global _start

.section .bss
__base.bss:
buffer:
    .zero 1*(20)

.section .rodata
__base.rodata:

.section .data
__base.data:
output:
output.dayt:
    .byte 0x0
output.dayu:
    .byte 0x0
    .ascii "/"
output.montht:
    .byte 0x0
output.monthu:
    .byte 0x0
    .ascii "/"
output.yearm:
    .byte 0x0
output.yearh:
    .byte 0x0
output.yeart:
    .byte 0x0
output.yearu:
    .byte 0x0
    .byte 0x0A
.equ output.len, .-output

.section .text
__base.text:
_start:
    mov rcx,3000-1583+1
    mov rdi, 1583
_start.repeat:
    call easter
    call show
    inc rdi
    loopnz _start.repeat
    xor rdi, rdi
    mov eax, 60
    syscall
show:
    push rcx
    push rdi
    mov rax,r14
    mov rdx,0
    mov rbx,10
    div rbx
    add rax,0x30
    add rdx,0x30
    mov byte ptr [output.montht],al
    mov byte ptr [output.monthu],dl
    mov rax,r15
    mov rdx,0
    mov rbx,10
    div rbx
    add rax,0x30
    add rdx,0x30
    mov byte ptr [output.dayt],al
    mov byte ptr [output.dayu],dl
    mov rax,rdi
    mov rbx,10
    xor rdx,rdx
    div rbx
    add dl,0x30
    mov byte ptr [output.yearu],dl
    xor rdx,rdx
    div rbx
    add dl,0x30
    mov byte ptr [output.yeart],dl
    xor rdx,rdx
    div rbx
    add dl,0x30
    add al,0x30
    mov byte ptr [output.yearh],dl
    mov byte ptr [output.yearm],al
    mov rdx, OFFSET FLAT:output.len
    mov rsi, OFFSET FLAT:output
    mov edi, 1
    mov eax, 1
    syscall
    pop rdi
    pop rcx
    ret
easter:
    mov rax,rdi
    mov rbx,19
    xor rdx,rdx
    div rbx
    inc rdx
    mov r15,rdx
    mov rax,rdi
    mov rbx,100
    xor rdx,rdx
    div rbx
    add rax,1
    mov r14,rax
    mov rax,r14
    mov rbx,3
    xor rdx,rdx
    mul rbx
    mov rbx,4
    xor rdx,rdx
    div rbx
    sub rax,12
    mov r13,rax
    mov rax,r14
    mov rbx,8
    xor rdx,rdx
    mul rbx
    add rax,5
    mov rbx,25
    xor rdx,rdx
    div rbx
    sub rax,5
    mov r12,rax
    mov rax,rdi
    mov rbx,5
    xor rdx,rdx
    mul rbx
    mov rbx,4
    xor rdx,rdx
    div rbx
    sub rax,10
    sub rax,r13
    mov r11,rax
    mov rax,r15
    mov rbx,11
    xor rdx,rdx
    mul rbx
    add rax,20
    add rax,r12
    sub rax,r13
    mov rbx,30
    xor rdx,rdx
    div rbx
    cmp rdx,24
    je easter.adjust_epacta
    cmp rdx,25
    jne easter.done_epacta
    cmp r15,11
    jle easter.done_epacta
easter.adjust_epacta:
    inc rdx
easter.done_epacta:
    mov r10,rdx
    mov rax,44
    sub rax,r10
    cmp rax,21
    jge easter.done_full_moon
    add rax,30
easter.done_full_moon:
    mov r9,rax
    mov rax,r11
    add rax,r9
    mov rbx,7
    xor rdx,rdx
    div rbx
    mov rax,r9
    add rax,7
    sub rax,rdx
    mov r8,rax
    mov rax,r8
    mov rdx,3
    cmp rax,31
    jle easter.done_easter
    sub rax,31
    add rdx,1
easter.done_easter:
    mov r14,rdx
    mov r15,rax
    ret
