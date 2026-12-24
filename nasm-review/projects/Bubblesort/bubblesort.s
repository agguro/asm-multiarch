# Source: nasm-archive/projects/Bubblesort/bubblesort.asm
# description:  Demonstration of the BubbleSort Algorithm, with or without optimzing steps.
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
    .quad 154
    .quad 2144
    .quad 119
    .quad 98
    .quad 4
    .quad 520
    .quad 2
    .quad 75
    .quad 15
    .quad 0
    .quad -85
    .quad -4
    .quad -78
    .quad -54
    .quad -485
    .quad -458
    .quad -25
    .quad -92
    .quad -233
    .quad 720
    .quad 368
    .quad 547
    .quad 758
    .quad 8
    .quad -233
    .quad 72
    .quad -36
    .quad 854
    .quad -775
    .quad 807
.equ array.length, (.-array)/datasize
title:
title.start:
    .ascii "Bubblesort Algorithm - Agguro 2012"
    .byte 10
.equ title.length, .-title.start
opt0:
opt0.start:
    .ascii "Optimization step: no optimization"
    .byte 10
.equ opt0.length, .-opt0.start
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
    mov rsi, OFFSET FLAT:opt0
    mov rdx, OFFSET FLAT:opt0.length
    call Print.string
    mov rsi, OFFSET FLAT:unsorted
    mov rdx, OFFSET FLAT:unsorted.length
    call Print.string
    call ShowArray
BubbleSort:
    xor r8,r8
    xor r9,r9
BubbleSort.repeat:
    mov rdx, 0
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
    mov qword ptr [rsi-datasize*2], rbx
    mov qword ptr [rsi-datasize], rax
    mov rdx,1
    inc r9
BubbleSort.next:
    inc r8
    sub rsi, OFFSET FLAT:datasize
    inc rcx
    cmp rcx, OFFSET FLAT:array.length-1
    jle BubbleSort.for
BubbleSort.until:
    cmp rdx,1
    je BubbleSort.repeat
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
