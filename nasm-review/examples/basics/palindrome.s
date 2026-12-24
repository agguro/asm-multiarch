# Source: nasm-archive/examples/basics/palindrome.asm
# description: The program checks if a given string is a palindrome. If no string is passed on
.intel_syntax noprefix
.code64
.global _start

.section .bss
__base.bss:

.section .data
__base.data:
usage:
usage.start:
    .ascii "Palindrome by Agguro."
    .byte 10
    .ascii "usage: palindrome string1 string2 ..."
    .byte 10
.equ usage.length, .-usage.start
txt:
txt.is:
    .ascii " is "
.equ txt.islength, .-txt.is
txt.no:
    .ascii "not "
.equ txt.nolength, .-txt.no
txt.yes:
    .ascii "a palindrome."
    .byte 10
.equ txt.yeslength, .-txt.yes

.section .text
__base.text:
_start:
    pop rcx
    cmp rcx,2
    jl _start.noArguments
    pop rax
    dec rcx
_start.repeat:
    pop rsi
    call String.length
    mov rdx,rax
    call String.write
    push rsi
    mov rsi, OFFSET FLAT:txt.is
    mov rdx, OFFSET FLAT:txt.islength
    call String.write
    pop rsi
    call Palindrome.check
    jnc _start.isPalindrome
    mov rsi, OFFSET FLAT:txt.no
    mov rdx, OFFSET FLAT:txt.nolength
    call String.write
_start.isPalindrome:
    mov rsi, OFFSET FLAT:txt.yes
    mov rdx, OFFSET FLAT:txt.yeslength
    call String.write
_start.until:
    loop _start.repeat
    jmp Exit
_start.noArguments:
    mov rsi, OFFSET FLAT:usage
    mov rdx, OFFSET FLAT:usage.length
    call String.write
    jmp Exit
Exit:
    xor rdi, rdi
    mov eax, 60
    syscall
Palindrome:
Palindrome.check:
    push rsi
    push rdi
    push rax
    push rcx
    call String.length
    mov rdi,rsi
    add rdi,rax
    dec rdi
    shr rax,1
    mov rcx,rax
Palindrome.repeat:
    mov al,byte ptr [rsi]
    mov ah,byte ptr [rdi]
    cmp al,ah
    jne Palindrome.noPalindrome
    inc rsi
    dec rdi
    dec rcx
    jnz Palindrome.repeat
    clc
    jmp Palindrome.done
Palindrome.noPalindrome:
    stc
Palindrome.done:
    pop rcx
    pop rax
    pop rdi
    pop rsi
    ret
String:
String.length:
    push rsi
    push rcx
    xor rcx,rcx
String.repeat:
    lodsb
    cmp al,0
    je String.done
    inc rcx
    jmp String.repeat
String.done:
    mov rax,rcx
    pop rcx
    pop rsi
    ret
String.write:
    push rcx
    mov edi, 1
    mov eax, 1
    syscall
    pop rcx
    ret
