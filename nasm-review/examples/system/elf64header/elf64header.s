# Source: nasm-archive/examples/system/elf64header/elf64header.asm
# description:  Small, self-contained 64-bit ELF executable for NASM
__start:
.intel_syntax noprefix
.code64
# org 0x00400000
ehdr:
    .byte 0x7F
    .ascii "ELF"
    .byte 2
    .byte 1
    .byte 1
    .byte 0
.if (8)
    .zero (8)
.endif
    .short 2
    .short 0x3e
    .long 1
    .quad _start
    .quad phdr - __start
    .quad 0
    .long 0
    .short ehdrsize
    .short phdrsize
    .short 1
    .short 0
    .short 0
    .short 0
.equ ehdrsize, . - ehdr
phdr:
    .long 1
    .long 5
    .quad 0
    .quad __start
    .quad __start
    .quad filesize
    .quad filesize
    .quad 0x200000
.equ phdrsize, . - phdr
_start:
    xor rax,rax
    mov edi,1
    mov esi, OFFSET FLAT:message
    mov edx, OFFSET FLAT:message.len
    inc rax
syscll:
    syscall
    xor rdi,rdi
    mov al,0x3c
    jmp syscll
message:
    .ascii "Hello, world!"
    .byte 0x0a
.equ message.len, .-message
.equ filesize, . - __start
