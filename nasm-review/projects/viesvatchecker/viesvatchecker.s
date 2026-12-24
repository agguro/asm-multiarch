# Source: nasm-archive/projects/viesvatchecker/viesvatchecker.asm
.intel_syntax noprefix
.code64

.section .bss
__base.bss:
sockfd:
    .zero 8*(1)
sock_addr:
    .zero 8*(1)
buffer:
    .zero 1*(1000)
.equ buffer.length, .-buffer

.section .data
__base.data:
request:
    .ascii "POST /taxation_customs/vies/vatResponse.html HTTP/1.1"
    .byte 13
    .byte 10
    .ascii "Host: ec.europa.eu"
    .byte 13
    .byte 10
    .ascii "User-Agent: Mozilla/5.0 (X11; Ubuntu; Linux x86_64; rv:34.0) Gecko/20100101 Firefox/34.0"
    .byte 13
    .byte 10
    .ascii "Accept: application/json;text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8"
    .byte 13
    .byte 10
    .ascii "Accept-Language: en-US,en;q=0.5"
    .byte 13
    .byte 10
    .ascii "Referer: http://ec.europa.eu/taxation_customs/vies/vieshome.do"
    .byte 10
    .ascii "Connection: close"
    .byte 13
    .byte 10
    .ascii "Content-Type: application/x-www-form-urlencoded"
    .byte 13
    .byte 10
    .ascii "Content-Length: 62"
    .byte 13
    .byte 10
    .byte 13
    .byte 10
    .ascii "memberStateCode=XX&number=9876543210&action=check&check=Verify"
.equ request.length, .-request
socketerror:
    .ascii "socket error"
    .byte 10
.equ socketerror.length, .-socketerror
connecterror:
    .ascii "connection error"
    .byte 10
.equ connecterror.length, .-connecterror
connected:
    .ascii "Connected"
    .byte 10
.equ connected.length, .-connected
disconnected:
    .ascii "Connection closed"
    .byte 10
.equ disconnected.length, .-disconnected
crlf:
    .byte 10

.section .text
__base.text:
.global _start
_start:
    mov rax, 41
    mov rdi, 2
    mov rsi, 1
    xor rdx, rdx
    syscall
    and rax, rax
    jl _start.socketerror
    mov QWORD ptr [sockfd], rax
    xor r8, r8
    mov r8, 0x67774393
    push r8
    pushw 0x5000
    pushw 2
    mov QWORD ptr [sock_addr], rsp
    mov rax, 42
    mov rdi, QWORD ptr [sockfd]
    mov rsi, QWORD ptr [sock_addr]
    mov rdx, 16
    syscall
    and rax, rax
    jl _start.connecterror
    mov rsi, OFFSET FLAT:connected
    mov rdx, OFFSET FLAT:connected.length
    mov rdi, 1
    mov rax, 1
    syscall
    mov rax, 44
    mov rdi, QWORD ptr [sockfd]
    mov rsi, OFFSET FLAT:request
    mov rdx, OFFSET FLAT:request.length
    mov rcx, 0
    mov r8, 0
    mov r9, 0
    syscall
_start.receive:
    mov rax, 45
    mov rdi, QWORD ptr [sockfd]
    mov rsi, OFFSET FLAT:buffer
    mov rdx, OFFSET FLAT:buffer.length
    mov rcx, 0
    mov r8, 0
    mov r9, 0
    syscall
    and rax, rax
    jz _start.endreceive
    mov rdx, rax
    mov rax, 1
    mov rdi, 1
    mov rsi, OFFSET FLAT:buffer
    syscall
    jmp _start.receive
_start.endreceive:
    mov rax, 1
    mov rdi, 1
    mov rsi, OFFSET FLAT:crlf
    mov rdx, 1
    syscall
    mov rax, 3
    mov rdi, QWORD ptr [sockfd]
    syscall
    mov rsi, OFFSET FLAT:disconnected
    mov rdx, OFFSET FLAT:disconnected.length
    mov rdi, 1
    mov rax, 1
    syscall
    xor rdi, rdi
    mov rax, 60
    syscall
_start.connecterror:
    mov rsi, OFFSET FLAT:connecterror
    mov rdx, OFFSET FLAT:connecterror.length
    jmp _start.print
_start.socketerror:
    mov rsi, OFFSET FLAT:socketerror
    mov rdx, OFFSET FLAT:socketerror.length
    jmp _start.print
_start.print:
    mov rdi, 1
    mov rax, 1
    syscall
_start.exit:
    xor rdi, rdi
    mov rax, 60
    syscall
