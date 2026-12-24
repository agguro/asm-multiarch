# Source: nasm-archive/examples/interprocess-communication/pipedemo3.asm
# description: In this example a parent process write into the pipe.  The child process then
.intel_syntax noprefix
.code64

.section .bss
__base.bss:
p:
p.read:
    .zero 4*(1)
p.write:
    .zero 4*(1)
buffer:
    .zero 1*(20)

.section .data
__base.data:
message:
    .ascii "One of the fundamental features that makes Linux and other Unices useful is the 'pipe'."
    .ascii "Pipes allow separate processes to communicate without having been designed explicitly "
    .ascii "to work together. This allows tools quite narrow in their function to be combined in complex ways."
.equ message.len, .-message
eol:
    .byte 10
pipeerror:
    .ascii "pipe error"
.equ pipeerror.len, .-pipeerror
forkerror:
    .ascii "fork error"
.equ forkerror.len, .-forkerror
childfailed:
    .ascii "Child failed"
    .byte 10
.equ childfailed.len, .-childfailed
childsucces:
    .ascii "Child finished"
    .byte 10
    .byte 10
.equ childsucces.len, .-childsucces

.section .text
__base.text:
.global _start
_start:
    mov rdi, OFFSET FLAT:p
    mov eax, 22
    syscall
    jns _start.fork
    mov rdx, OFFSET FLAT:pipeerror.len
    mov rsi, OFFSET FLAT:pipeerror
    mov edi, 2
    mov eax, 1
    syscall
    mov edi, 1
    mov eax, 60
    syscall
_start.fork:
    mov eax, 57
    syscall
    and rax,rax
    jnz child
    jns parent
    mov rdx, OFFSET FLAT:pipeerror.len
    mov rsi, OFFSET FLAT:pipeerror
    mov edi, 2
    mov eax, 1
    syscall
    mov edi, 1
    mov eax, 60
    syscall
child:
    xor rdi,rdi
    mov edi,dword ptr [p.write]
    mov eax, 3
    syscall
child.read:
    mov edi,dword ptr [p.read]
    mov edx, 40
    mov rsi, OFFSET FLAT:buffer
    mov eax, 0
    syscall
    mov r8,rax
    and rax,rax
    jz child.close
    mov rdx, r8
    mov rsi, OFFSET FLAT:buffer
    mov edi, 1
    mov eax, 1
    syscall
    mov edx, 1
    mov rsi, OFFSET FLAT:eol
    mov edi, 1
    mov eax, 1
    syscall
    mov edi, 1
    mov eax, 74
    syscall
    jmp child.read
child.close:
    mov edi,dword ptr [p.read]
    mov eax, 3
    syscall
    xor rdi, rdi
    mov eax, 60
    syscall
parent:
    mov edi,dword ptr [p.read]
    mov eax, 3
    syscall
    mov edi,dword ptr [p.write]
    mov rdx, OFFSET FLAT:message.len
    mov rsi, OFFSET FLAT:message
    mov eax, 1
    syscall
    mov edi,dword ptr [p.write]
    mov eax, 3
    syscall
    xor r10, r10
    xor rdx, rdx
    xor rsi, rsi
    xor rdi, rdi
    mov eax, 61
    syscall
    and rax,rax
    jnz parent.childsuccess
    mov rdx, OFFSET FLAT:childfailed.len
    mov rsi, OFFSET FLAT:childfailed
    mov edi, 2
    mov eax, 1
    syscall
    mov edi, 1
    mov eax, 60
    syscall
parent.childsuccess:
    mov rdx, OFFSET FLAT:childsucces.len
    mov rsi, OFFSET FLAT:childsucces
    mov edi, 1
    mov eax, 1
    syscall
    xor rdi, rdi
    mov eax, 60
    syscall
