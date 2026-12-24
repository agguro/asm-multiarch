# Source: nasm-archive/examples/common-gateway-interface/postrequest.asm
# Description:  Get the post parameters.
.intel_syntax noprefix
.code64

.section .bss
__base.bss:
oldbrkaddr:
    .zero 8*(1)
contentlength:
    .zero 8*(1)
buffer:
    .zero 1*(1)
.equ buffer.length, .-buffer

.section .rodata
__base.rodata:
top:
    .ascii "Content-type: text/html"
    .byte 0x0A
    .byte 0x0A
    .ascii "<!DOCTYPE html><html><head><title>CGI : Get POST parameters</title></head>"
    .ascii "<body><pre><h1>Get POST parameters</h1><br /><span>"
    .byte 10
requiredVar:
    .ascii "CONTENT_LENGTH"
.equ requiredVar.length, .-requiredVar
    .ascii ": <i><b>"
.equ top.length, .-top
nrparams:
    .ascii "</b></i> bytes.</span><br /><span>parameters stripped from HTTP header: <i><b>"
.equ nrparams.length, .-nrparams
table:
    .ascii "</b></i><br /><br />"
    .ascii "<table align=\"left\" width=\"25"
    .byte 0x25
    .ascii "\" border=\"0\" cellpadding=\"0\" cellspacing=\"0\" class=\"params\">"
    .ascii "<tr><td><b><u>name</u></b></td><td><b><u>value</u></b></td></tr><tr><td class=\"name\">"
.equ table.length, .-table
newcolumn:
    .ascii "</td><td class=\"value\">"
.equ newcolumn.length, .-newcolumn
middle:
    .ascii "</td></tr><tr><td class=\"name\">"
.equ middle.length, .-middle
bottom:
    .ascii "</td></tr></table></pre></body></html>"
.equ bottom.length, .-bottom
htmlbr:
    .ascii "<br />"
.equ htmlbr.length, .-htmlbr

.section .text
__base.text:
.global _start
_start:
    mov rdx, OFFSET FLAT:top.length
    mov rsi, OFFSET FLAT:top
    mov edi, 1
    mov eax, 1
    syscall
    pop rax
    pop rax
    pop rax
    cld
_start.getvariable:
    pop rsi
    or rsi,rsi
    jz _start.done
    mov rcx, OFFSET FLAT:requiredVar.length
    mov rdi, OFFSET FLAT:requiredVar
    rep cmpsb
    jne _start.getvariable
    inc rsi
    xor rcx,rcx
_start.nextparamstringchar:
    xor rax,rax
    lodsb
    cmp al,0
    je _start.endofparamstring
    xor rdx,rdx
    mov rbx,10
    imul rcx,rbx
    mov byte ptr [buffer],al
    and al,0x0F
    add rcx,rax
    push rsi
    push rcx
    mov rdx, OFFSET FLAT:buffer.length
    mov rsi, OFFSET FLAT:buffer
    mov edi, 1
    mov eax, 1
    syscall
    pop rcx
    pop rsi
    jmp _start.nextparamstringchar
_start.endofparamstring:
    mov qword ptr [contentlength],rcx
    mov rdx, OFFSET FLAT:nrparams.length
    mov rsi, OFFSET FLAT:nrparams
    mov edi, 1
    mov eax, 1
    syscall
    xor rdi, rdi
    mov eax, 12
    syscall
    mov qword ptr [oldbrkaddr],rax
    add rax,qword ptr [contentlength]
    mov rdi, rax
    mov eax, 12
    syscall
    and rax,rax
    jz _start.done
    mov rdx, qword ptr [contentlength]
    mov rsi, qword ptr [oldbrkaddr]
    xor rdi, rdi
    mov eax, 0
    syscall
    mov edi, 1
    mov eax, 1
    syscall
    mov rdx, OFFSET FLAT:table.length
    mov rsi, OFFSET FLAT:table
    mov edi, 1
    mov eax, 1
    syscall
    mov rsi,qword ptr [oldbrkaddr]
_start.nextbyte:
    xor rax,rax
    lodsb
    push rsi
    cmp al,0
    je _start.done
    cmp al,61
    je _start.newcolumn
    cmp al,38
    je _start.newrow
    mov byte ptr [buffer], al
    mov rsi, OFFSET FLAT:buffer
    mov rdx, OFFSET FLAT:buffer.length
    jmp _start.writechar
_start.newcolumn:
    mov rsi, OFFSET FLAT:newcolumn
    mov rdx, OFFSET FLAT:newcolumn.length
    jmp _start.writechar
_start.newrow:
    mov rsi, OFFSET FLAT:middle
    mov rdx, OFFSET FLAT:middle.length
_start.writechar:
    mov edi, 1
    mov eax, 1
    syscall
    pop rsi
    jmp _start.nextbyte
_start.done:
    mov rdi, qword ptr [oldbrkaddr]
    mov eax, 12
    syscall
    mov rdx, OFFSET FLAT:bottom.length
    mov rsi, OFFSET FLAT:bottom
    mov edi, 1
    mov eax, 1
    syscall
    xor rdi, rdi
    mov eax, 60
    syscall
