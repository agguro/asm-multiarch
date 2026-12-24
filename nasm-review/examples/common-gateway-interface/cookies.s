# Source: nasm-archive/examples/common-gateway-interface/cookies.asm
# Description:  set cookies
.intel_syntax noprefix
.code64

.section .data
__base.data:
cookies:
    .ascii "Set-Cookie:UserID=XYZ"
    .byte 10
    .ascii "Set-Cookie:Password=******"
    .byte 10
    .ascii "Set-Cookie:Domain=www.agguro.org"
    .byte 10
    .ascii "Set-Cookie:Path=/"
    .byte 10
    .ascii "Content-type: text/html"
    .byte 10
    .byte 10
    .ascii "<pre>Check your browser cookies for UserID, Password, Domain and Path cookie</pre>"
.equ cookies.len, .-cookies

.section .text
__base.text:
.global _start
_start:
    mov rdx, OFFSET FLAT:cookies.len
    mov rsi, OFFSET FLAT:cookies
    mov edi, 1
    mov eax, 1
    syscall
    xor rdi, rdi
    mov eax, 60
    syscall
