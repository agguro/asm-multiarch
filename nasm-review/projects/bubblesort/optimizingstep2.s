# Source: nasm-archive/projects/bubblesort/optimizingstep2.asm
.equ datasize,8
.equ TRUE,1
.equ FALSE,0
.intel_syntax noprefix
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
