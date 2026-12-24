# Source: nasm-archive/snippets/Conversion-routines/Strings/toupper.asm
# description: convert a zero-terminated alphanumeric string to uppercase.
.intel_syntax noprefix
.code64

.section .text
__base.text:
.global toupper
toupper:
    push rdi
    push rsi
    push rax
    mov rsi,rdi
    cld
toupper.repeat:
    lodsb
    and al, al
    jz toupper.done
    cmp al, 97
    jb toupper.skip
    cmp al, 122
    ja toupper.skip
toupper.change:
    and al,0xDF
toupper.skip:
    stosb
    jmp toupper.repeat
toupper.done:
    pop rax
    pop rsi
    pop rdi
    ret
