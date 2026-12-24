# Source: nasm-archive/projects/vatchecker/vatchecker-cgi.asm
.intel_syntax noprefix
.code64

.section .bss
__base.bss:
sockfd:
    .zero 8*(1)
sock_addr:
    .zero 8*(1)
memorymap:
    .zero 8*(1)
bytesreceived:
    .zero 8*(1)
buffer:
    .zero 1*(100)
.equ buffer.length, .-buffer
oldbrkaddr:
    .zero 8*(1)
charbuffer:
    .zero 1*(1)
content:
    .zero 8*(1)
pfds:
pfds.stdin:
    .zero 4*(1)
pfds.stdout:
    .zero 4*(1)

.section .data
__base.data:
requestmethod:
    .ascii "REQUEST_METHOD=POST"
.equ requestmethod.length, .-requestmethod
contentlength:
    .ascii "CONTENT_LENGTH="
.equ contentlength.length, .-contentlength
ipaddress:
    .byte 46
    .byte 183
    .byte 139
    .byte 140
request:
    .ascii "GET /check/"
request.countrycode:
    .ascii "/"
request.vatnumber:
    .ascii "/"
    .ascii "/"
    .ascii " HTTP/1.1"
    .byte 10
    .ascii "Host: localhost"
    .byte 10
    .ascii "Accept: application/json"
    .byte 10
    .ascii "Accept-Language: en-US,en;q=0.5"
    .byte 10
    .ascii "Connection: close"
    .byte 10
    .byte 10
.equ request.length, .-request
socketerror:
    .ascii "socket error"
    .byte 10
.equ socketerror.length, .-socketerror
connecterror:
    .ascii "connection error"
    .byte 10
.equ connecterror.length, .-connecterror
pipeerror:
    .ascii "pipe error"
    .byte 10
.equ pipeerror.length, .-pipeerror
crlf:
    .byte 10
reply:
    .ascii "Content-type: text/html"
    .byte 0x0A
    .byte 0x0A
.equ reply.length, .-reply

.section .text
__base.text:
.global _start
_start:
    pop rax
    pop rax
    pop rax
    mov rbp, rsp
    cld
_start.getrequestmethod:
    pop rsi
    or rsi, rsi
    jz _start.exit
    mov rcx, OFFSET FLAT:requestmethod.length
    mov rdi, OFFSET FLAT:requestmethod
    rep cmpsb
    jne _start.getrequestmethod
    mov rsp, rbp
    cld
_start.getcontentlength:
    pop rsi
    or rsi, rsi
    jz _start.exit
    mov rcx, OFFSET FLAT:contentlength.length
    mov rdi, OFFSET FLAT:contentlength
    rep cmpsb
    jne _start.getcontentlength
    xor rcx, rcx
_start.nextparamstringchar:
    xor rax, rax
    lodsb
    and al, al
    je _start.endofparamstring
    xor rdx, rdx
    mov rbx, 10
    imul rcx, rbx
    and al, 0x0F
    add rcx, rax
    jmp _start.nextparamstringchar
_start.endofparamstring:
    add rax, QWORD ptr [content]
    add rax, 3
    mov rdi, rax
    mov rax, 12
    syscall
    cmp rax, 0
    je _start.exit
    mov rsi, QWORD ptr [oldbrkaddr]
    mov rdx, QWORD ptr [content]
    mov rdi, 1
    mov rax, 1
    syscall
    mov rdi, OFFSET FLAT:pfds
    mov rax, 22
    syscall
    js _start.pipeerror
    mov rax, 41
    mov rdi, 2
    mov rsi, 1
    xor rdx, rdx
    syscall
    and rax, rax
    jl _start.socketerror
    mov QWORD ptr [sockfd], rax
    xor r8, r8
    mov r8d, [ipaddress]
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
    mov rax, 44
    mov rdi, QWORD ptr [sockfd]
    mov rsi, OFFSET FLAT:request
    mov rdx, OFFSET FLAT:request.length
    mov rcx, 0
    mov r8, 0
    mov r9, 0
    syscall
    xor r12, r12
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
    add r12, rax
    mov rdx, rax
    mov rax, 1
    mov edi, DWORD ptr [pfds.stdout]
    mov rsi, OFFSET FLAT:buffer
    syscall
    jmp _start.receive
_start.endreceive:
    mov qword ptr [bytesreceived], r12
    mov rax, 3
    mov rdi, QWORD ptr [sockfd]
    syscall
    mov rdi, 0
    mov rax, 12
    syscall
    mov qword ptr [memorymap], rax
    mov rdi, rax
    add rdi, qword ptr [bytesreceived]
    mov rax, 12
    syscall
    mov r12, qword ptr [bytesreceived]
    mov r8, qword ptr [memorymap]
_start.getnextbytes:
    mov edi, DWORD ptr [pfds.stdin]
    mov rsi, OFFSET FLAT:buffer
    mov rdx, OFFSET FLAT:buffer.length
    mov rax, 0
    syscall
    sub r12, rax
    mov rcx, rax
    mov rdi, r8
    add r8, rax
    cld
    rep movsb
    and r12, r12
    jnz _start.getnextbytes
    mov rsi, OFFSET FLAT:reply
    mov rdx, OFFSET FLAT:reply.length
    mov edi, 1
    mov rax, 1
    syscall
    mov rsi, qword ptr [memorymap]
    mov rdx, qword ptr [bytesreceived]
    add rsi, 183
    sub rdx, 183
    mov edi, 1
    mov rax, 1
    syscall
_start.endread:
    mov rdi, qword ptr [memorymap]
    mov rax, 12
    syscall
    jmp _start.exit
_start.connecterror:
    mov rsi, OFFSET FLAT:connecterror
    mov rdx, OFFSET FLAT:connecterror.length
    jmp _start.print
_start.socketerror:
    mov rsi, OFFSET FLAT:socketerror
    mov rdx, OFFSET FLAT:socketerror.length
    jmp _start.print
_start.pipeerror:
    mov rsi, OFFSET FLAT:pipeerror
    mov rdx, OFFSET FLAT:pipeerror.length
_start.print:
    mov rdi, 1
    mov rax, 1
    syscall
_start.exit:
    xor rdi, rdi
    mov rax, 60
    syscall
