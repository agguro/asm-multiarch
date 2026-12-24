# Source: nasm-archive/examples/networking/httpserver.asm
# description: A very very basic httpserver demonstration.
.intel_syntax noprefix
.code64
.set __field, 0
.equ STRUC_SOCKETADDR_IN, __field
.equ STRUC_SOCKETADDR_IN.sin_family, __field
.set __field, __field + 2*(1)
.equ STRUC_SOCKETADDR_IN.sin_port, __field
.set __field, __field + 2*(1)
.equ STRUC_SOCKETADDR_IN.sin_addr, __field
.set __field, __field + 4*(1)
.equ STRUC_SOCKETADDR_IN.sin_pad, __field
.set __field, __field + 1*(8)
.equ STRUC_SOCKETADDR_IN_size, (__field-STRUC_SOCKETADDR_IN)

.section .text
__base.text:

.section .bss
__base.bss:
sockfd:
    .zero 8*(1)
sock_addr:
    .zero 8*(1)

.section .data
__base.data:
server_listening:
    .ascii "server is listening"
    .byte 10
.equ server_listening.length, .-server_listening
lf:
    .byte 10
trying:
    .ascii "starting..."
.equ trying.length, .-trying
dot:
    .ascii "."
buffer:
.if (1024)
    .zero (1024)
.endif
.equ buffer.length, .-buffer
reply:
    .ascii "HTTP/1.1 200 OK"
    .byte 10
    .ascii "Server: demo web server"
    .byte 10
    .ascii "Content-length: 295"
    .byte 10
    .ascii "Content-Type: text/html"
    .byte 10
    .ascii "Set-Cookie:UserID=XYZ"
    .byte 10
    .ascii "Set-Cookie:Password=******"
    .byte 10
    .ascii "Set-Cookie:Domain=www.agguro.be"
    .byte 10
    .ascii "Set-Cookie:Path=/"
    .byte 10
    .byte 10
    .ascii "<!DOCTYPE html><html><head><title>demo w"
    .ascii "ebserver</title></head><body><h1>Demo we"
    .ascii "bserver</h1><form method=\"post\" action=\""
    .ascii "http://localhost:4444/\"><input type=\"tex"
    .ascii "t\" name=\"inputfield\" value=\"type somethi"
    .ascii "ng\" /><button type= \"submit\" name=\"submi"
    .ascii "t\" value=\"name\">Send data</button></form"
    .ascii "></body></html>"
    .byte 0
.equ reply.length, .-reply
socketerror:
    .ascii "socketerror"
    .byte 10
.equ socketerror.length, .-socketerror
listenerror:
    .ascii "listenerror"
    .byte 10
.equ listenerror.length, .-listenerror
binderror:
    .ascii "binderror"
    .byte 10
.equ binderror.length, .-binderror
port:
    .byte 17
    .byte 92
version:
    .ascii "demo httpserver v0.1 (by Agguro)"
    .byte 10
    .ascii "inspir(at)ed by asmutils(c) (see:http://asm.sourceforge.net/asmutils.html)"
    .byte 10
    .ascii "license: GNU General Public License, version 2"
    .byte 10
    .ascii "(https://www.gnu.org/licenses/old-licenses/gpl-2.0-standalone.html)"
    .byte 10
.equ version.length, .-version

.section .text
.global _start
_start:
    pop rax
    pop rsi
    pop rsi
    push rsi
    push rsi
    push rax
    cmp rax,2
    jl _start.start
    mov rax,qword ptr [rsi]
    mov rdx,7957695011148363309
    xor rdx,rax
    jz _start.showversion
    mov dx,30253
    xor dx,ax
    jnz _start.start
_start.showversion:
    mov rdx, OFFSET FLAT:version.length
    mov rsi, OFFSET FLAT:version
    mov edi, 1
    mov eax, 1
    syscall
    xor rdi, rdi
    mov eax, 60
    syscall
_start.start:
    push rax
    xor rdx, rdx
    mov esi, 1
    mov edi, 2
    mov eax, 41
    syscall
    cmp rax,0
    jz _start.socketerror
    mov qword ptr [sockfd], rax
    xor r8,r8
    mov r8,0x100007F
    push r8
    pushw [port]
    pushw 2
    mov qword ptr [sock_addr],rsp
    mov rdx, OFFSET FLAT:trying.length
    mov rsi, OFFSET FLAT:trying
    mov edi, 1
    mov eax, 1
    syscall
_start.tryagain:
    mov edx, 16
    mov rsi, qword ptr [sock_addr]
    mov rdi, qword ptr [sockfd]
    mov eax, 49
    syscall
    and rax,rax
    js _start.checkerror
    jmp _start.bindsucces
_start.checkerror:
    cmp rax,-98
    jne _start.binderror
    mov edx, 1
    mov rsi, OFFSET FLAT:dot
    mov edi, 1
    mov eax, 1
    syscall
    jmp _start.tryagain
_start.bindsucces:
    mov edx, 1
    mov rsi, OFFSET FLAT:lf
    mov edi, 1
    mov eax, 1
    syscall
    xor rsi, rsi
    mov rdi, qword ptr [sockfd]
    mov eax, 50
    syscall
    and rax,rax
    jnz _start.listenerror
    mov rdx, OFFSET FLAT:server_listening.length
    mov rsi, OFFSET FLAT:server_listening
    mov edi, 1
    mov eax, 1
    syscall
_start.acceptloop:
    xor rdx, rdx
    xor rsi, rsi
    mov rdi, qword ptr [sockfd]
    mov eax, 43
    syscall
    test rax,rax
    js _start.acceptloop
    mov r12,rax
    xor r10, r10
    mov edx, 1
    xor rsi, rsi
    or rdi, -1
    mov eax, 61
    syscall
    xor r10, r10
    mov edx, 1
    xor rsi, rsi
    or rdi, -1
    mov eax, 61
    syscall
    mov eax, 57
    syscall
    and rax, rax
    jz _start.serveclient
    mov rdi, r12
    mov eax, 3
    syscall
    jmp _start.acceptloop
_start.serveclient:
    mov rdx, OFFSET FLAT:buffer.length
    mov rsi, OFFSET FLAT:buffer
    mov rdi, r12
    mov eax, 0
    syscall
    mov rdx, rax
    mov rsi, OFFSET FLAT:buffer
    mov edi, 1
    mov eax, 1
    syscall
    mov edx, 1
    mov rsi, OFFSET FLAT:lf
    mov edi, 1
    mov eax, 1
    syscall
    mov rdx, OFFSET FLAT:reply.length
    mov rsi, OFFSET FLAT:reply
    mov rdi, r12
    mov eax, 1
    syscall
    mov rdi, r12
    mov eax, 3
    syscall
    xor rdi, rdi
    mov eax, 60
    syscall
_start.binderror:
    mov rsi, OFFSET FLAT:binderror
    mov rdx, OFFSET FLAT:binderror.length
    jmp _start.print
_start.listenerror:
    mov rsi, OFFSET FLAT:listenerror
    mov rdx, OFFSET FLAT:listenerror.length
    jmp _start.print
_start.socketerror:
    mov rsi, OFFSET FLAT:socketerror
    mov rdx, OFFSET FLAT:socketerror.length
_start.print:
    mov edi, 1
    mov eax, 1
    syscall
_start.exit:
    xor rdi, rdi
    mov eax, 60
    syscall
