# Source: nasm-archive/snippets/Conversion-routines/Strings/tolower.asm
# description: convert a zero-terminated alphanumeric string to uppercase.
.intel_syntax noprefix
.code64

.section .text
__base.text:
.global tolower
tolower:
    push rdi
    push rsi
    push rax
    mov rsi,rdi
    cld
tolower.repeat:
    lodsb
    and al, al
    jz tolower.done
    cmp al, 97
    jb tolower.skip
    cmp al, 122
    ja tolower.skip
tolower.change:
    or al,0x20
tolower.skip:
    stosb
    jmp tolower.repeat
tolower.done:
    pop rax
    pop rsi
    pop rdi
    ret
