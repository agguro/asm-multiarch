# Source: nasm-archive/examples/math/minmax/minmax.asm
# description: Determine the minimum and maximum from a list of integers (wordsize).
.intel_syntax noprefix
.code64
.global _start

.section .bss
__base.bss:

.section .data
__base.data:
numlist:
    .short 56
    .short 45
    .short 36
    .short 67
    .short 76
    .short 22
    .short 89
    .short 12
    .short 29
    .short 83
.equ numlist.length, .-numlist
min:
    .short 0
max:
    .short 0

.section .text
__base.text:
_start:
    mov rbx, OFFSET FLAT:numlist.length
    and rbx,rbx
    jz exit
    shr rbx,1
    mov rsi, OFFSET FLAT:numlist
    cld
    mov rcx,rbx
repeat:
    lodsw
    cmp rcx,rbx
    je firstMinMax
    cmp ax,word ptr [max]
    jg newMax
    cmp ax,word ptr [min]
    jl newMin
next:
    loop repeat
    jmp exit
firstMinMax:
    mov word ptr [min],ax
newMax:
    mov word ptr [max],ax
    jmp next
newMin:
    mov word ptr [min],ax
    jmp next
exit:
    mov ax,word ptr [min]
    mov bx,word ptr [max]
    xor rdi, rdi
    mov eax, 60
    syscall
