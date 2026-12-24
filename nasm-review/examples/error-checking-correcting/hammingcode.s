# Source: nasm-archive/examples/error-checking-correcting/hammingcode.asm
# description: shows the 7,4 and 8,4 hammingcode of a given 4 bits dataword
.intel_syntax noprefix
.code64

.section .bss
__base.bss:
bitBuffer:
    .zero 1*(1)
hammingcode:
    .zero 1*(1)

.section .data
__base.data:
databits:
    .byte 0b00001011
title:
    .ascii "Hammingcode demo by Agguro - 2012"
    .byte 10
    .ascii "Databits       : "
.equ title.len, .-title
hamming74:
    .byte 10
    .ascii "Hamming(7,4)   : "
.equ hamming74.len, .-hamming74
hamming84:
    .byte 10
    .ascii "hamming(8,4)   : "
.equ hamming84.len, .-hamming84
endofline:
    .byte 10
.equ endofline.len, .-endofline

.section .text
__base.text:
.global _start
_start:
prepare:
    mov al,byte ptr [databits]
    shl al,4
    mov cl,1
    xor bl,bl
prepare.bitgroup:
    clc
    rcl ah,1
    push rcx
prepare.bit:
    dec cl
    cmp cl,0
    jne prepare.process
    pop rcx
    shl cl,1
    jmp prepare.bitgroup
prepare.process:
    shl ax,1
    inc bl
    cmp bl,4
    jge prepare.done
    jmp prepare.bit
prepare.done:
    shr ax,7
calculate:
    xor rcx,rcx
    mov rdx,rax
    mov cl,1
calculate.nextPosition:
    push rax
    push rcx
    dec cl
    shl al,cl
    pop rcx
calculate.repeat:
    shl ax,cl
    shl al,cl
    cmp al,0
    jnz calculate.repeat
    clc
    test ah,ah
    jpe calculate.parityEven
    stc
calculate.parityEven:
    push rcx
    rcl dh,1
    shl dl,1
    dec rcx
    shl dx ,cl
    pop rcx
    pop rax
    shl cl,1
    cmp cl,4
    jle calculate.nextPosition
calculateParityBit:
    clc
    mov al,dh
    test al,al
    jpe calculateParityBit.done
    stc
calculateParityBit.done:
    rcl al,1
    mov byte ptr [hammingcode],al
    mov rsi, OFFSET FLAT:title
    mov rdx, OFFSET FLAT:title.len
    call write
    mov al,byte ptr [databits]
    shl al,4
    mov cl,4
    call write.bits
    mov rsi, OFFSET FLAT:hamming74
    mov rdx, OFFSET FLAT:hamming74.len
    call write
    mov al,byte ptr [hammingcode]
    mov cl,7
    call write.bits
    mov rsi, OFFSET FLAT:hamming84
    mov rdx, OFFSET FLAT:hamming84.len
    call write
    mov al,byte ptr [hammingcode]
    mov cl,8
    call write.bits
    mov rsi, OFFSET FLAT:endofline
    mov rdx, OFFSET FLAT:endofline.len
    call write
    xor rdi, rdi
    mov eax, 60
    syscall
write:
    push rax
    push rcx
    mov edi, 1
    mov eax, 1
    syscall
    pop rcx
    pop rax
    ret
write.bits:
    clc
    mov rsi, OFFSET FLAT:bitBuffer
write.repeat:
    rcl al,1
    adc byte ptr [rsi],48
    mov rdx,1
    call write
    mov byte ptr [rsi],0
    loop write.repeat
    ret
