# Source: nasm-archive/examples/interprocess-communication/pipedemo4.asm
.intel_syntax noprefix
.code64

.section .bss
__base.bss:
pfds:
pfds.read:
    .zero 4*(1)
pfds.write:
    .zero 4*(1)
buffer:
    .zero 1*(1022)

.section .rodata
__base.rodata:
msg1:
    .ascii "writing to file descriptor #"
.equ msg1.len, .-msg1
msg2:
    .ascii "reading from file descriptor #"
.equ msg2.len, .-msg2
data:
    .ascii "this is the test sentence"
.equ data.len, .-data
msg3:
    .ascii "read "
    .byte 0x22
.equ msg3.len, .-msg3
msg4:
    .byte 0x22
    .byte 10
.equ msg4.len, .-msg4
pipeerror:
    .ascii "pipe call error"
.equ pipeerror.len, .-pipeerror

.section .data
__base.data:
pfdread:
    .byte 0x30
    .byte 10
pfdwrite:
    .byte 0x30
    .byte 10
output:
    .quad msg1
    .quad msg1.len
    .quad pfdwrite
    .quad 2
    .quad msg2
    .quad msg2.len
    .quad pfdread
    .quad 2
    .quad msg3
    .quad msg3.len
    .quad buffer
nread:
    .quad 0
    .quad msg4
    .quad msg4.len

.section .text
__base.text:
.global _start
_start:
    mov rdi, OFFSET FLAT:pfds
    mov eax, 22
    syscall
    jns _start.startpipe
    mov rdx, OFFSET FLAT:pipeerror.len
    mov rsi, OFFSET FLAT:pipeerror
    mov edi, 2
    mov eax, 1
    syscall
    mov edi, 1
    mov eax, 60
    syscall
_start.startpipe:
    mov eax,[pfds.read]
    add byte ptr [pfdread],al
    mov eax,[pfds.write]
    add byte ptr [pfdwrite],al
    mov edi, dword ptr [pfds.write]
    mov rdx, OFFSET FLAT:data.len
    mov rsi, OFFSET FLAT:data
    mov eax, 1
    syscall
    mov edi, dword ptr [pfds.read]
    mov edx, 1022
    mov rsi, OFFSET FLAT:buffer
    mov eax, 0
    syscall
    mov [nread],rax
    mov edx, 7
    mov rsi, OFFSET FLAT:output
    mov edi, 1
    mov eax, 20
    syscall
    xor rdi, rdi
    mov eax, 60
    syscall
