# Source: nasm-archive/projects/modulo97/libmodulo97.asm
# description:  Modulo 97 routines archive file
.intel_syntax noprefix
.code64
.global modulo97.calculate
.global modulo97.check
.global modulo97.checkLength
.global modulo97.parseNumber

.section .text
__base.text:
modulo97.checkLength:
    push rdi
    push rsi
    xchg rdi, rsi
    xor rcx, rcx
    not rcx
    xor rax, rax
    cld
    repne scasb
    neg rcx
    dec rcx
    dec rcx
    clc
    xor rsi, rcx
    jz modulo97.checkLength.done
    stc
modulo97.checkLength.done:
    mov rax, rcx
    pop rsi
    pop rdi
    ret
modulo97.parseNumber:
    push rsi
    cmp rdi, 20
    je modulo97.parseNumber.error
    mov rcx, rdi
    xor rdx, rdx
modulo97.parseNumber.repeat:
    xor rax, rax
    lodsb
    cmp al, 48
    jb modulo97.parseNumber.error
    cmp al, 57
    ja modulo97.parseNumber.error
    and al, 0x0F
    add rdx, rax
    mov rax, rdx
    cmp rcx, 1
    je modulo97.parseNumber.noerror
    shl rax, 1
    shl rdx, 3
    add rdx, rax
    loop modulo97.parseNumber.repeat
modulo97.parseNumber.noerror:
    clc
    jmp modulo97.parseNumber.done
modulo97.parseNumber.error:
    mov rax, rdi
    sub rax, rcx
    inc rax
    stc
modulo97.parseNumber.done:
    pop rsi
    ret
modulo97.check:
    mov rax, rdi
    mov rbx, 100
    xor rdx, rdx
    div rbx
    mov rcx, rdx
    mov rdi, rax
    call modulo97.calculate
    clc
    xor rcx, rax
    je modulo97.check.done
    stc
modulo97.check.done:
    ret
modulo97.calculate:
    mov rax, rdi
    mov rbx, 97
    xor rdx, rdx
    div rbx
    mov rax, rdx
    ret
