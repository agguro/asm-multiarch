# Source: nasm-archive/examples/basics/cpuid.asm
# description:  Checks if CPUID instruction is supported and if yes, shows also the Vendor ID
.intel_syntax noprefix

.section .data
__base.data:
output:
    .ascii "The processor Vendor ID is '"
output.regEBXvalue:
    .ascii "xxxx"
output.regEDXvalue:
    .ascii "xxxx"
output.regECXvalue:
    .ascii "xxxx"
    .ascii "'"
    .byte 10
.equ output.len, .-output
nosupport:
    .ascii "CPUID is not supported"
    .byte 10
.equ nosupport.len, .-nosupport

.section .text
__base.text:
.global _start
_start:
.code64
    pushfq
    pop rax
    mov ecx,eax
    xor eax,0x200000
    push rax
    popfq
    pushfq
    pop rax
    xor eax,ecx
    shr eax,21
    and eax,1
    push rcx
    popfq
    jnz _start.supported
.code64
    mov rdx, OFFSET FLAT:nosupport.len
    mov rsi, OFFSET FLAT:nosupport
    mov edi, 1
    mov eax, 1
    syscall
    mov eax, 60
    syscall
_start.supported:
    xor eax,eax
    cpuid
    mov [output.regEBXvalue],ebx
    mov [output.regEDXvalue],edx
    mov [output.regECXvalue],ecx
    mov rdx, OFFSET FLAT:output.len
    mov rsi, OFFSET FLAT:output
    mov edi, 1
    mov eax, 1
    syscall
    mov eax, 60
    syscall
