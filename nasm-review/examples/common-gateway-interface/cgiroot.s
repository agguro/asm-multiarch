# Source: nasm-archive/examples/common-gateway-interface/cgiroot.asm
# Description: returns the cgi root directory in a webpage. The program is the same as cwd.asm
.intel_syntax noprefix
.code64

.section .bss
__base.bss:
heapstart:
    .zero 8*(1)

.section .rodata
__base.rodata:
httpheader:
    .ascii "Content-type: text/html"
    .byte 10
    .byte 10
.equ httpheader.len, .-httpheader
error500:
    .ascii "Error 500: Internal Server Error"
    .byte 10
.equ error500.len, .-error500
errorNoMemory:
    .ascii "[cgiroot error] out of memory error"
    .byte 10
.equ errorNoMemory.len, .-errorNoMemory

.section .text
__base.text:
.global _start
_start:
    mov rdx, OFFSET FLAT:httpheader.len
    mov rsi, OFFSET FLAT:httpheader
    mov edi, 1
    mov eax, 1
    syscall
    xor rdi, rdi
    mov eax, 12
    syscall
    and rax,rax
    js error
    mov qword ptr [heapstart],rax
repeat:
    add rax,16
    mov rdi, rax
    mov eax, 12
    syscall
    cmp rdi,rax
    jne error
    sub rdi,qword ptr [heapstart]
    mov rsi,rdi
    mov rdi, qword ptr [heapstart]
    mov eax, 79
    syscall
    and rax,rax
    jns printcwd
    mov rax,rdi
    add rax,rsi
    jmp repeat
printcwd:
    mov rdx, rax
    mov rsi, qword ptr [heapstart]
    mov edi, 1
    mov eax, 1
    syscall
    mov rdi, qword ptr [heapstart]
    mov eax, 12
    syscall
    jmp exit
error:
    mov rdx, OFFSET FLAT:errorNoMemory.len
    mov rsi, OFFSET FLAT:errorNoMemory
    mov edi, 2
    mov eax, 1
    syscall
    mov rdx, OFFSET FLAT:error500.len
    mov rsi, OFFSET FLAT:error500
    mov edi, 1
    mov eax, 1
    syscall
exit:
    xor rdi, rdi
    mov eax, 60
    syscall
