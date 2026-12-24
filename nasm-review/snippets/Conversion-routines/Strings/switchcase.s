# Source: nasm-archive/snippets/Conversion-routines/Strings/switchcase.asm
# description: switch the case of a zero-terminated alphanumeric string.
.intel_syntax noprefix
.code64

.section .text
__base.text:
.global switchcase
switchcase:
    push rdi
    push rsi
    push rax
    mov rsi,rdi
    cld
switchcase.repeat:
    lodsb
    and al, al
    jz switchcase.done
    cmp al, 65
    jb switchcase.skip
    cmp al, 90
    jbe switchcase.change
    cmp al, 97
    jb switchcase.skip
    cmp al, 122
    ja switchcase.skip
switchcase.change:
    xor al, 0b00100000
switchcase.skip:
    stosb
    jmp switchcase.repeat
switchcase.done:
    pop rax
    pop rsi
    pop rdi
    ret
