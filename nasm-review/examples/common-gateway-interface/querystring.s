# Source: nasm-archive/examples/common-gateway-interface/querystring.asm
# Description: Get the URL parameters and displays them in a HTML table.
.intel_syntax noprefix
.code64

.section .bss
__base.bss:
buffer:
    .zero 1*(1)
.equ buffer.len, .-buffer

.section .rodata
__base.rodata:
top:
    .ascii "Content-type: text/html"
    .byte 0x0A
    .byte 0x0A
    .ascii "<!DOCTYPE html><html><head><title>CGI : Get URL parameters</title></head>"
    .ascii "<body><pre><h1>Get URL parameters</h1>"
.equ top.len, .-top
tabletop:
    .ascii "<table align=\"left\" width=\"25"
    .byte 0x25
    .ascii "\" border=\"0\" cellpadding=\"0\" cellspacing=\"0\" class=\"params\">"
    .ascii "<tr><td><b><u>name</u></b></td><td><b><u>value</u></b></td></tr><tr><td class=\"name\">"
.equ tabletop.len, .-tabletop
newcolumn:
    .ascii "</td><td class=\"value\">"
.equ newcolumn.len, .-newcolumn
middle:
    .ascii "</td></tr><tr><td class=\"name\">"
.equ middle.len, .-middle
noparams:
    .ascii "<b>no url parameters</b>"
.equ noparams.len, .-noparams
tablebttm:
    .ascii "</td></tr></table>"
.equ tablebttm.len, .-tablebttm
bottom:
    .ascii "</pre></body></html>"
.equ bottom.len, .-bottom
htmlbr:
    .ascii "<br />"
.equ htmlbr.len, .-htmlbr
requiredVar:
    .ascii "QUERY_STRING"
.equ requiredVar.len, .-requiredVar

.section .text
__base.text:
.global _start
_start:
    mov rsi, OFFSET FLAT:top
    mov rdx, OFFSET FLAT:top.len
    call _start.write
    pop rax
    pop rax
    pop rax
    cld
_start.getvariable:
    pop rsi
    or rsi,rsi
    je _start.done
    mov rcx, OFFSET FLAT:requiredVar.len
    mov rdi, OFFSET FLAT:requiredVar
    rep cmpsb
    jne _start.getvariable
    xor rcx,rcx
    mov rbx,rsi
_start.nextparamstringchar:
    lodsb
    cmp al,0
    je _start.endofparamstring
    inc rcx
    jmp _start.nextparamstringchar
_start.endofparamstring:
    dec rcx
    cmp rcx,0
    je _start.noparameters
    push rcx
    push rbx
    mov rsi, OFFSET FLAT:tabletop
    mov rdx, OFFSET FLAT:tabletop.len
    call _start.write
    pop rbx
    pop rcx
    mov rsi,rbx
    inc rsi
_start.getparamchar:
    xor rax,rax
    lodsb
    cmp al,0
    je _start.tablebottom
    push rsi
    cmp al,61
    je _start.newcolumn
    cmp al,38
    je _start.newrow
    mov byte ptr [buffer],al
    mov rsi, OFFSET FLAT:buffer
    mov rdx, OFFSET FLAT:buffer.len
    jmp _start.getnextparam
_start.newcolumn:
    mov rsi, OFFSET FLAT:newcolumn
    mov rdx, OFFSET FLAT:newcolumn.len
    jmp _start.getnextparam
_start.newrow:
    mov rsi, OFFSET FLAT:middle
    mov rdx, OFFSET FLAT:middle.len
_start.getnextparam:
    call _start.write
    pop rsi
    jmp _start.getparamchar
_start.tablebottom:
    mov rsi, OFFSET FLAT:tablebttm
    mov rdx, OFFSET FLAT:tablebttm.len
    call _start.write
    jmp _start.done
_start.noparameters:
    mov rsi, OFFSET FLAT:noparams
    mov rdx, OFFSET FLAT:noparams.len
    call _start.write
_start.done:
    mov rsi, OFFSET FLAT:bottom
    mov rdx, OFFSET FLAT:bottom.len
    call _start.write
    xor rdi, rdi
    mov eax, 60
    syscall
_start.write:
    mov edi, 1
    mov eax, 1
    syscall
    ret
