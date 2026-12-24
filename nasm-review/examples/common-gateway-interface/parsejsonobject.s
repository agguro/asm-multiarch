# Source: nasm-archive/examples/common-gateway-interface/parsejsonobject.asm
# Description: reply data in the form of a JSON object.  After building this application,you need
.intel_syntax noprefix
.code64

.section .bss
__base.bss:
oldbrkaddr:
    .zero 8*(1)
charbuffer:
    .zero 1*(1)
content:
    .zero 8*(1)

.section .rodata
__base.rodata:
requestmethod:
    .ascii "REQUEST_METHOD=POST"
.equ requestmethod.len, .-requestmethod
contentlength:
    .ascii "CONTENT_LENGTH="
.equ contentlength.len, .-contentlength
top:
    .ascii "Content-type: text/html"
    .byte 0x0A
    .byte 0x0A
    .ascii "{\""
.equ top.len, .-top
middle:
    .ascii "\":\""
.equ middle.len, .-middle
separator:
    .ascii "\",\""
.equ separator.len, .-separator
bottom:
    .ascii "\"}"
.equ bottom.len, .-bottom

.section .text
__base.text:
.global _start
_start:
    pop rax
    pop rax
    pop rax
    mov rbp,rsp
    cld
_start.getrequestmethod:
    pop rsi
    or rsi,rsi
    jz _start.exit
    mov rcx, OFFSET FLAT:requestmethod.len
    mov rdi, OFFSET FLAT:requestmethod
    rep cmpsb
    jne _start.getrequestmethod
    mov rsp,rbp
    cld
_start.getcontentlength:
    pop rsi
    or rsi,rsi
    jz _start.exit
    mov rcx, OFFSET FLAT:contentlength.len
    mov rdi, OFFSET FLAT:contentlength
    rep cmpsb
    jne _start.getcontentlength
    xor rcx,rcx
_start.nextparamstringchar:
    xor rax,rax
    lodsb
    and al,al
    je _start.endofparamstring
    xor rdx,rdx
    mov rbx,10
    imul rcx,rbx
    and al,0x0F
    add rcx,rax
    jmp _start.nextparamstringchar
_start.endofparamstring:
    mov qword ptr [content],rcx
    xor rdi, rdi
    mov eax, 12
    syscall
    mov qword ptr [oldbrkaddr],rax
    add rax,qword ptr [content]
    mov rdi, rax
    mov eax, 12
    syscall
    cmp rax,0
    je _start.exit
    mov rdx, qword ptr [content]
    mov rsi, qword ptr [oldbrkaddr]
    xor rdi, rdi
    mov eax, 0
    syscall
    mov rdx, OFFSET FLAT:top.len
    mov rsi, OFFSET FLAT:top
    mov edi, 1
    mov eax, 1
    syscall
    mov rsi,qword ptr [oldbrkaddr]
    cld
_start.repeat:
    lodsb
    and al,al
    jz _start.endloop
    cmp al,61
    je _start.printmiddle
    cmp al,38
    je _start.printseparator
    cmp al,43
    jne _start.printchar
    mov al,32
_start.printchar:
    push rsi
    mov byte ptr [charbuffer],al
    mov edx, 1
    mov rsi, OFFSET FLAT:charbuffer
    mov edi, 1
    mov eax, 1
    syscall
    pop rsi
    jmp _start.repeat
_start.printmiddle:
    push rsi
    mov rdx, OFFSET FLAT:middle.len
    mov rsi, OFFSET FLAT:middle
    mov edi, 1
    mov eax, 1
    syscall
    pop rsi
    jmp _start.repeat
_start.printseparator:
    push rsi
    mov rdx, OFFSET FLAT:separator.len
    mov rsi, OFFSET FLAT:separator
    mov edi, 1
    mov eax, 1
    syscall
    pop rsi
    jmp _start.repeat
_start.endloop:
    mov rdx, OFFSET FLAT:bottom.len
    mov rsi, OFFSET FLAT:bottom
    mov edi, 1
    mov eax, 1
    syscall
    mov rdi, qword ptr [oldbrkaddr]
    mov eax, 12
    syscall
_start.exit:
    xor rdi, rdi
    mov eax, 60
    syscall
