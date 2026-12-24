# Source: nasm-archive/examples/pseudo-random-generators/congruentialrng.asm
# description: Create pseudo random number x in an interval [a,b] using the
.intel_syntax noprefix
.code64

.section .bss
__base.bss:
buffer:
    .zero 1*(1)

.section .data
__base.data:
random:
    .ascii "0"
.equ random.len, .-random
table:
    .byte 0
    .byte 0
    .byte 0
    .byte 0
    .byte 0
    .byte 0
    .byte 0
    .byte 0
    .byte 0
tableline1:
    .ascii "number of generated "
.equ tableline1.len, .-tableline1
tableline2:
    .ascii "'s : "
.equ tableline2.len, .-tableline2
seed:
    .quad 0

.section .text
__base.text:
.global _start
_start:
    mov rcx,255
    call initRandomGenerator
nextRandom:
    push rcx
    mov rdi, OFFSET FLAT:random
repeat:
    mov rax,1
    mov rdx,9
    call generateRandom
    mov rdx,rax
    mov rsi, OFFSET FLAT:table
    add rsi,rdx
    dec rsi
    inc byte ptr [rsi]
    call nibble2hexascii
    cld
    stosb
    mov rdx, OFFSET FLAT:random.len
    mov rsi, OFFSET FLAT:random
    mov edi, 1
    mov eax, 1
    syscall
    pop rcx
    dec rcx
    and rcx,rcx
    jz printStatistics
    push rcx
    mov al,44
    call writeChar
    pop rcx
    jmp nextRandom
printStatistics:
    mov al,10
    call writeChar
    mov rcx,9
    mov rsi, OFFSET FLAT:table
nextLine:
    push rsi
    mov rsi, OFFSET FLAT:tableline1
    mov rdx, OFFSET FLAT:tableline1.len
    call writeLine
    mov rax,10
    sub rax,rcx
    call byte2decascii
    call writeDecimal
    mov rsi, OFFSET FLAT:tableline2
    mov rdx, OFFSET FLAT:tableline2.len
    call writeLine
    pop rsi
    xor rax,rax
    lodsb
    call byte2decascii
    call writeDecimal
    mov al,10
    call writeChar
    loop nextLine
    xor rdi, rdi
    mov eax, 60
    syscall
initRandomGenerator:
    rdtsc
    rol rdx,32
    or rax,rdx
    mov qword ptr [seed],rax
    ret
generateRandom:
    dec rax
    push rax
    clc
    sub rdx,rax
    mov rbx,rdx
    call congruentialrng
    xor rdx,rdx
    idiv rbx
    cmp rdx,0
    jnz generateRandom.skip
    add rdx,rbx
generateRandom.skip:
    pop rax
    add rdx,rax
    mov rax,rdx
    ret
congruentialrng:
    push rbx
    push rdx
    xor rdx,rdx
    mov rax,qword ptr [seed]
    mov rbx,69069
    mul rbx
    add rax,362437
    mov qword ptr [seed],rax
    pop rdx
    pop rbx
    ret
writeDecimal:
    ror eax,16
    and al,al
    jz gettenthts
    call writeChar
gettenthts:
    rol eax,8
    and al,al
    jz getdigits
    call writeChar
getdigits:
    rol eax,8
    call writeChar
    ret
writeChar:
    push rdx
    push rsi
    mov byte ptr [buffer],al
    mov rdx,1
    mov rsi, OFFSET FLAT:buffer
    jmp _write
writeLine:
    push rdx
    push rsi
_write:
    push rdi
    push rcx
    push rax
    mov edi, 1
    mov eax, 1
    syscall
    pop rax
    pop rcx
    pop rdi
    pop rsi
    pop rdx
    ret
byte2decascii:
    push rbx
    push rcx
    push rdx
    push r8
    xor rcx,rcx
    xor r8,r8
    mov rbx,10
byte2decascii.repeat:
    xor rdx,rdx
    idiv rbx
    or dl,48
    shrd r8,rdx,8
    inc rcx
    and al,al
    jnz byte2decascii.repeat
    shl rcx,3
    shld rax,r8,cl
    pop r8
    pop rdx
    pop rcx
    pop rbx
    ret
nibble2hexascii:
    and al,0x0F
    or al,48
    cmp al,57
    jbe nibble2hexascii.done
    add al,7
nibble2hexascii.done:
    ret
