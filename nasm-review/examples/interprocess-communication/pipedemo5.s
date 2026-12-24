# Source: nasm-archive/examples/interprocess-communication/pipedemo5.asm
# description: A demonstration on pipes and fork based on an example from Beej's Guide to IPC
.intel_syntax noprefix
.code64

.section .bss
__base.bss:
pdfs:
pdfs.read:
    .zero 4*(1)
pdfs.write:
    .zero 4*(1)
buffer:
    .zero 1*(1022)

.section .rodata
__base.rodata:
childwrite:
    .ascii "Child - writing to pipe"
    .byte 10
.equ childwrite.len, .-childwrite
childexit:
    .ascii "Child - exiting"
    .byte 10
.equ childexit.len, .-childexit
parentreading:
    .ascii "Parent - reading from pipe..."
    .byte 10
.equ parentreading.len, .-parentreading
parentreads:
    .ascii "Parent - reads: "
.equ parentreads.len, .-parentreads
parentwaiting:
    .byte 10
    .ascii "waiting for child"
    .byte 10
.equ parentwaiting.len, .-parentwaiting
exit:
    .ascii "done."
    .byte 10
.equ exit.len, .-exit
pipeerror:
    .ascii "pipe error"
.equ pipeerror.len, .-pipeerror
forkerror:
    .ascii "fork error"
.equ forkerror.len, .-forkerror
waiterror:
    .ascii "wait error"
.equ waiterror.len, .-waiterror

.section .data
__base.data:
data:
    .ascii "this is the test sentence"
.equ data.len, .-data

.section .text
__base.text:
.global _start
_start:
    mov rdi, OFFSET FLAT:pdfs
    mov eax, 22
    syscall
    and rax, rax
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
    and rax, rax
    jns _start.continue
    mov rdx, OFFSET FLAT:forkerror.len
    mov rsi, OFFSET FLAT:forkerror
    mov edi, 2
    mov eax, 1
    syscall
    mov edi, 1
    mov eax, 60
    syscall
_start.continue:
    jz _start.child
    mov rdx, OFFSET FLAT:parentreading.len
    mov rsi, OFFSET FLAT:parentreading
    mov edi, 1
    mov eax, 1
    syscall
    mov edi,dword ptr [pdfs.read]
    mov edx, 1024
    mov rsi, OFFSET FLAT:buffer
    mov eax, 0
    syscall
    mov r15,rax
    mov rdx, OFFSET FLAT:parentreads.len
    mov rsi, OFFSET FLAT:parentreads
    mov edi, 1
    mov eax, 1
    syscall
    mov rdx, r15
    mov rsi, OFFSET FLAT:buffer
    mov edi, 1
    mov eax, 1
    syscall
    mov rdx, OFFSET FLAT:parentwaiting.len
    mov rsi, OFFSET FLAT:parentwaiting
    mov edi, 1
    mov eax, 1
    syscall
    xor r10, r10
    xor rdx, rdx
    xor rsi, rsi
    xor rdi, rdi
    mov eax, 61
    syscall
    jns _start.exit
    mov rdx, OFFSET FLAT:waiterror.len
    mov rsi, OFFSET FLAT:waiterror
    mov edi, 2
    mov eax, 1
    syscall
_start.exit:
    mov rdx, OFFSET FLAT:exit.len
    mov rsi, OFFSET FLAT:exit
    mov edi, 1
    mov eax, 1
    syscall
    mov eax, 60
    syscall
_start.child:
    mov rdx, OFFSET FLAT:childwrite.len
    mov rsi, OFFSET FLAT:childwrite
    mov edi, 1
    mov eax, 1
    syscall
    mov edi,dword ptr [pdfs.write]
    mov rdx, OFFSET FLAT:data.len
    mov rsi, OFFSET FLAT:data
    mov eax, 1
    syscall
    mov rdx, OFFSET FLAT:childexit.len
    mov rsi, OFFSET FLAT:childexit
    mov edi, 1
    mov eax, 1
    syscall
    xor rdi, rdi
    mov eax, 60
    syscall
