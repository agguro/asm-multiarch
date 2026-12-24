# Source: nasm-archive/projects/Bubblesort/optimizingstep1.asm
.equ datasize,8
.equ TRUE,1
.equ FALSE,0
.intel_syntax noprefix
BubbleSort:
    xor r8,r8
    xor r9,r9
    mov r10, OFFSET FLAT:array.length
BubbleSort.repeat:
    mov rdx, OFFSET FLAT:FALSE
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
    mov rdx, OFFSET FLAT:TRUE
    inc r9
BubbleSort.next:
    inc r8
    sub rsi, OFFSET FLAT:datasize
    inc rcx
    cmp rcx,r10
    jle BubbleSort.for
BubbleSort.until:
    dec r10
    cmp rdx, OFFSET FLAT:TRUE
    je BubbleSort.repeat
