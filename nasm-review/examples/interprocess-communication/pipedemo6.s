# Source: nasm-archive/examples/interprocess-communication/pipedemo6.asm
# Description: Most examples about pipes with fork are about how a parent reads from a child
.intel_syntax noprefix
.code64

.section .bss
__base.bss:
p0:
p0.read:
    .zero 4*(1)
p0.write:
    .zero 4*(1)
p1:
p1.read:
    .zero 4*(1)
p1.write:
    .zero 4*(1)
buffer:
    .zero 1*(1)

.section .data
__base.data:
message:
    .byte 10
    .ascii "One of the fundamental features that makes Linux and other Unices useful is the 'pipe'."
    .byte 10
    .ascii "Pipes allow separate processes to communicate without having been designed explicitly to work together."
    .byte 10
    .ascii "This allows tools quite narrow in their function to be combined in complex ways."
    .byte 10
    .ascii "In this example the child process reads this message and writes it into the write end of the first pipe, one by one."
    .byte 10
    .ascii "The parent process will read the bytes from the read end of the first pipe and writes it to STDOUT, one by one."
    .byte 10
    .ascii "When all bytes are read the parent informs the child that it can terminate by writing into the second pipe."
    .byte 10
    .byte 0
datareceived:
    .byte 10
    .ascii "--- end of data ---"
    .byte 10
.equ datareceived.length, .-datareceived
pipeerror:
    .ascii "pipe call error"
.equ pipeerror.length, .-pipeerror
forkerror:
    .ascii "fork error"
.equ forkerror.length, .-forkerror

.section .text
__base.text:
.global _start
_start:
    mov rdi, OFFSET FLAT:p0
    mov eax, 22
    syscall
    js errorpipe
    mov rdi, OFFSET FLAT:p1
    mov eax, 22
    syscall
    js errorpipe
    mov eax, 57
    syscall
    and rax, rax
    js errorfork
    jnz parent
child:
    mov edi, dword ptr [p0.read]
    mov eax, 3
    syscall
    mov edi, dword ptr [p1.write]
    mov eax, 3
    syscall
    mov rsi, OFFSET FLAT:message
child.repeat:
    lodsb
    and al, al
    jz child.done
    mov byte ptr [buffer], al
    push rsi
    mov edi, dword ptr [p0.write]
    mov edx, 1
    mov rsi, OFFSET FLAT:buffer
    mov eax, 1
    syscall
    pop rsi
    jmp child.repeat
child.done:
    mov edi, dword ptr [p0.write]
    mov eax, 3
    syscall
    mov edi, dword ptr [p1.read]
    mov edx, 1
    mov rsi, OFFSET FLAT:buffer
    mov eax, 0
    syscall
    xor rdi, rdi
    mov eax, 60
    syscall
parent:
    mov edi, dword ptr [p0.write]
    mov eax, 3
    syscall
    mov edi, dword ptr [p1.read]
    mov eax, 3
    syscall
parent.repeat:
    mov edi, dword ptr [p0.read]
    mov edx, 1
    mov rsi, OFFSET FLAT:buffer
    mov eax, 0
    syscall
    and rax, rax
    jz allReceived
    mov edx, 1
    mov rsi, OFFSET FLAT:buffer
    mov edi, 1
    mov eax, 1
    syscall
    jmp parent.repeat
allReceived:
    mov rdx, OFFSET FLAT:datareceived.length
    mov rsi, OFFSET FLAT:datareceived
    mov edi, 1
    mov eax, 1
    syscall
    mov edi, dword ptr [p0.read]
    mov eax, 3
    syscall
    mov edi, dword ptr [p1.write]
    mov edx, 1
    mov rsi, OFFSET FLAT:buffer
    mov eax, 1
    syscall
    xor rdx, rdx
    xor rsi, rsi
    xor rdi, rdi
    mov eax, 61
    syscall
    xor rdi, rdi
    mov eax, 60
    syscall
errorpipe:
    mov rdx, OFFSET FLAT:pipeerror.length
    mov rsi, OFFSET FLAT:pipeerror
    mov edi, 1
    mov eax, 1
    syscall
    xor rdi, rdi
    mov eax, 60
    syscall
errorfork:
    mov rdx, OFFSET FLAT:forkerror.length
    mov rsi, OFFSET FLAT:forkerror
    mov edi, 1
    mov eax, 1
    syscall
    xor rdi, rdi
    mov eax, 60
    syscall
