# Source: nasm-archive/projects/bubblesort/bubblesort.asm
# Description:  Demonstration of the BubbleSort Algorithm, with or without optimzing steps.
.intel_syntax noprefix
.code64

.section .bss
__base.bss:
Buffer:
sign:
    .zero 1*(1)
decimal:
    .zero 1*(19)

.section .data
__base.data:
.equ datasize, 8
array:
    .quad 9223372036854775807
    .quad 15421441199845202
    .quad 75
    .quad 15
    .quad 0
    .quad -854
    .quad -7854
    .quad -48545825
    .quad -9223372036854775808
.equ array.length, (.-array)/datasize
title:
title.start:
    .ascii "Bubblesort Algorithm - Agguro 2012"
    .byte 10
.equ title.length, .-title.start
opt2:
opt2.start:
    .ascii "Optimization step: no check after last swap"
    .byte 10
.equ opt2.length, .-opt2.start
unsorted:
unsorted.start:
    .ascii "The UNSORTED array:"
    .byte 10
    .ascii "-------------------"
    .byte 10
.equ unsorted.length, .-unsorted.start
sorted:
sorted.start:
    .byte 10
    .ascii "The SORTED array:"
    .byte 10
    .ascii "-----------------"
    .byte 10
.equ sorted.length, .-sorted.start
iterations:
iterations.start:
    .byte 10
    .ascii "Number of iterations: "
.equ iterations.length, .-iterations.start
swaps:
swaps.start:
    .ascii "Number of swaps     : "
.equ swaps.length, .-swaps.start
lf:
lf.start:
    .byte 10
.equ lf.length, .-lf.start

.section .text
__base.text:
.global _start
_start:
    pushfq
    push rax
    push rbx
    push rcx
    push rdx
    push rsi
    push r9
    push r8
    mov rsi, OFFSET FLAT:title
    mov rdx, OFFSET FLAT:title.length
    call Print.string
    mov rsi, OFFSET FLAT:opt2
    mov rdx, OFFSET FLAT:opt2.length
    call Print.string
    mov rsi, OFFSET FLAT:unsorted
    mov rdx, OFFSET FLAT:unsorted.length
    call Print.string
    call ShowArray
BubbleSort:
    xor r8,r8
    xor r9,r9
    mov r10, OFFSET FLAT:array.length
BubbleSort.repeat:
    mov r11, 0
    mov rcx,1
    mov rsi, OFFSET FLAT:array
BubbleSort.for:
    lodsq
    mov rbx, rax
    lodsq
    cmp rax, rbx
    jge BubbleSort.next
    xor rax, rbx
    xor rbx, rax
    xor rax, rbx
    mov r11, rcx
    mov qword ptr [rsi-datasize*2], rbx
    mov qword ptr [rsi-datasize], rax
    inc r9
BubbleSort.next:
    inc r8
    sub rsi, OFFSET FLAT:datasize
    inc rcx
    cmp rcx, r10
    jle BubbleSort.for
    mov r10, r11
BubbleSort.until:
    dec r10
    cmp r10, 0
    jg BubbleSort.repeat
    mov rsi, OFFSET FLAT:sorted
    mov rdx, OFFSET FLAT:sorted.length
    call Print.string
    call ShowArray
    mov rsi, OFFSET FLAT:iterations
    mov rdx, OFFSET FLAT:iterations.length
    call Print.string
    mov rax, r8
    call Convert
    call Print.integer
    call ClearBuffer
    mov rax, r9
    mov rsi, OFFSET FLAT:swaps
    mov rdx, OFFSET FLAT:swaps.length
    call Print.string
    call Convert
    call Print.integer
    call Print.linefeed
    pop r8
    pop r9
    pop rsi
    pop rdx
    pop rcx
    pop rbx
    pop rax
    popfq
Exit:
    xor rdi, rdi
    mov eax, 60
    syscall
ShowArray:
    push rcx
    push rsi
    mov rcx, OFFSET FLAT:array.length
    mov rsi, OFFSET FLAT:array
ShowArray.nextInteger:
    lodsq
    call Convert
    call Print.integer
    call ClearBuffer
    loop ShowArray.nextInteger
    pop rsi
    pop rcx
    ret
Convert:
    push rax
    push rbx
    push rdx
    push rdi
    push rcx
    mov rdi, OFFSET FLAT:sign
    mov byte ptr [rdi],32
    cmp rax, 0
    jge Convert.noSign
    mov byte ptr [rdi],45
    neg rax
Convert.noSign:
    mov rdi, OFFSET FLAT:decimal
    add rdi, 18
Convert.repeat:
    xor rdx, rdx
    mov rbx, 10
    div rbx
    or dl,48
    mov byte ptr [rdi],dl
    dec rdi
    cmp rax, 0
    jnz Convert.repeat
    mov dl ,byte ptr [sign]
    mov byte ptr [rdi], dl
    dec rdi
    mov rcx, rdi
    sub rcx, OFFSET FLAT:sign
    cmp rcx, 0
    jle Convert.end
    inc rcx
    mov al,32
    std
Convert.fill:
    stosb
    loop Convert.fill
Convert.end:
    pop rcx
    pop rdi
    pop rdx
    pop rbx
    pop rax
    ret
ClearBuffer:
    push rax
    push rcx
    push rdi
    mov rdi, OFFSET FLAT:Buffer
    mov rcx, 20
    xor rax, rax
    cld
ClearBuffer.repeat:
    stosb
    loop ClearBuffer.repeat
    pop rdi
    pop rcx
    pop rax
    ret
Print:
Print.integer:
    push rdx
    push rsi
    mov rsi, OFFSET FLAT:Buffer
    mov rdx, 20
    call Print.string
    call Print.linefeed
    pop rsi
    pop rdx
    ret
Print.linefeed:
    mov rsi, OFFSET FLAT:lf
    mov rdx, OFFSET FLAT:lf.length
Print.string:
    push rax
    push rdi
    push rcx
    mov edi, 1
    mov eax, 1
    syscall
    pop rcx
    pop rdi
    pop rax
    ret
