# Source: nasm-archive/projects/hexdump/hexdump.asm
# Description:  Captures incoming raw POST payload data and outputs
.intel_syntax noprefix
.code64

.section .bss
__base.bss:
oldbrkaddr:
    .zero 8*(1)
contentsize:
    .zero 8*(1)

.section .data
__base.data:
requestmethod:
    .ascii "REQUEST_METHOD=POST"
.equ requestmethod.length, .-requestmethod
contentlength:
    .ascii "CONTENT_LENGTH="
.equ contentlength.length, .-contentlength
top:
    .ascii "Content-type: text/html"
    .byte 0x0A
    .byte 0x0A
    .ascii "<!DOCTYPE html><html><head>"
    .ascii "<title>Show RAW POST DATA</title>"
    .ascii "</head><body>"
    .ascii "<pre><div id=\"chars\" style=\"float:left;margin-right:100px;\">"
.equ top.length, .-top
middle:
    .ascii "</div><div id=\"hex\" style=\"float:left; border-left: 1px solid #ccc;padding-left: 10px;\">"
.equ middle.length, .-middle
bottom:
    .ascii "</div></pre></body></html>"
.equ bottom.length, .-bottom
break_tag:
    .ascii "<br />"
.equ break_tag.length, .-break_tag
sizelimited:
    .ascii "Content-type: text/html"
    .byte 0x0A
    .byte 0x0A
    .ascii "This file is too long, sorry."
.equ sizelimited.length, .-sizelimited
.balign 2
charbuffer:
    .ascii "&#x"
charbuffer.value:
    .short 0
.equ charbuffer.length, .-charbuffer
hexbuffer:
    .ascii " "
hexbuffer.value:
    .short 0
.equ hexbuffer.length, .-hexbuffer

.section .text
__base.text:
.global _start
_start:
    pop rax
    pop rax
    push rsp
    pop r9
    cld
searchpostvar:
    pop rsi
    or rsi, rsi
    jz Exit
    mov rdi, OFFSET FLAT:requestmethod
    mov rcx, OFFSET FLAT:requestmethod.length
    rep cmpsb
    jne searchpostvar
    mov rsp, r9
find_len_loop:
    pop rsi
    or rsi, rsi
    jz Exit
    mov rdi, OFFSET FLAT:contentlength
    mov rcx, OFFSET FLAT:contentlength.length
    rep cmpsb
    jne find_len_loop
    xor rcx, rcx
    xor rax, rax
readdigit:
    lodsb
    and al, al
    jz endofdigits
    and al, 0x0F
    xor rdx, rdx
    mov rbx, 10
    imul rcx, rbx
    add rcx, rax
    jmp readdigit
endofdigits:
    cmp rcx, 1024*1024
    jg SizeLimited
    mov qword ptr [contentsize], rcx
    mov rdi, 0
    mov rax, 12
    syscall
    mov qword ptr [oldbrkaddr], rax
    add rax, qword ptr [contentsize]
    mov rdi, rax
    mov rax, 12
    syscall
    cmp rax, rdi
    jne Exit
    mov rdi, 0
    mov rsi, qword ptr [oldbrkaddr]
    mov rdx, qword ptr [contentsize]
    mov rax, 0
    syscall
    mov rdi, 1
    mov rsi, OFFSET FLAT:top
    mov rdx, OFFSET FLAT:top.length
    mov rax, 1
    syscall
    mov r10, 0
    call ConvertBuffer
    mov rdi, 1
    mov rsi, OFFSET FLAT:middle
    mov rdx, OFFSET FLAT:middle.length
    mov rax, 1
    syscall
    mov r10, 1
    call ConvertBuffer
    mov rdi, 1
    mov rsi, OFFSET FLAT:bottom
    mov rdx, OFFSET FLAT:bottom.length
    mov rax, 1
    syscall
    mov rdi, qword ptr [oldbrkaddr]
    mov rax, 12
    syscall
    jmp Exit
SizeLimited:
    mov rdi, 1
    mov rsi, OFFSET FLAT:sizelimited
    mov rdx, OFFSET FLAT:sizelimited.length
    mov rax, 1
    syscall
Exit:
    mov rdi, 0
    mov rax, 60
    syscall
ConvertBuffer:
    mov rsi, qword ptr [oldbrkaddr]
    mov rcx, qword ptr [contentsize]
    xor r8, r8
ConvertBuffer.repeat:
    xor rax, rax
    lodsb
    inc r8
    cmp r10, 1
    je ConvertBuffer.convert
    cmp al, 0x20
    jb ConvertBuffer.changetodot
    cmp al, 0x7E
    jbe ConvertBuffer.convert
ConvertBuffer.changetodot:
    mov al, 46
ConvertBuffer.convert:
    push rcx
    push rsi
    mov dl, al
    and dl, 0x0F
    cmp dl, 9
    jle ConvertBuffer.low_digit
    add dl, 7
ConvertBuffer.low_digit:
    add dl, 48
    mov dh, al
    shr dh, 4
    cmp dh, 9
    jle ConvertBuffer.high_digit
    add dh, 7
ConvertBuffer.high_digit:
    add dh, 48
    mov al, dh
    mov ah, dl
    cmp r10, 1
    je ConvertBuffer.toHex
    mov word ptr [charbuffer.value], ax
    mov rsi, OFFSET FLAT:charbuffer
    mov rdx, OFFSET FLAT:charbuffer.length
    jmp ConvertBuffer.write
ConvertBuffer.toHex:
    mov word ptr [hexbuffer.value], ax
    mov rsi, OFFSET FLAT:hexbuffer
    mov rdx, OFFSET FLAT:hexbuffer.length
ConvertBuffer.write:
    mov rdi, 1
    mov rax, 1
    syscall
    pop rsi
    pop rcx
    cmp r8, 32
    jl ConvertBuffer.continue
    xor r8, r8
    push rsi
    push rcx
    mov rdi, 1
    mov rsi, OFFSET FLAT:break_tag
    mov rdx, OFFSET FLAT:break_tag.length
    mov rax, 1
    syscall
    pop rcx
    pop rsi
ConvertBuffer.continue:
    dec rcx
    and rcx, rcx
    jnz ConvertBuffer.repeat
    ret
