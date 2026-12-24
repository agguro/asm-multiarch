# Source: nasm-archive/examples/basics/dealcards.asm
# description: Create a set of shuffled cards.
.intel_syntax noprefix
.code64

.section .data
__base.data:
shuffledcards:
.if (52)
    .zero (52)
.endif
buffer:
.if (2)
    .zero (2)
.endif
spacer:
    .ascii " "
eol:
    .byte 0x0A

.section .text
__base.text:
.global _start
_start:
    mov rdi, OFFSET FLAT:shuffledcards
    mov rsi,52
    call shuffle
    mov rdi, OFFSET FLAT:shuffledcards
    mov rsi,52
    call showCards
    mov rsi, OFFSET FLAT:eol
    mov rdx,1
    call writeString
    xor rdi, rdi
    mov eax, 60
    syscall
showCards:
    mov rcx,rsi
    mov rsi,rdi
    xor rax,rax
showCards.next:
    lodsb
    mov rbx,10
    xor rdx,rdx
    idiv rbx
    or dl,48
    mov byte ptr [buffer+1],dl
    mov rdx,2
    or al,48
    mov byte ptr [buffer],al
    push rcx
    push rsi
    mov rsi, OFFSET FLAT:buffer
    mov rdx,3
    call writeString
    pop rsi
    pop rcx
    loopnz showCards.next
    ret
writeString:
    mov edi, 1
    mov eax, 1
    syscall
    ret
shuffle:
    mov rbx,rsi
    xor r8,r8
shuffle.newcard:
    inc r8
    cmp r8,rbx
    jg shuffle.endshuffling
shuffle.tryagain:
    rdtsc
    shr rax,3
    xor ah,ah
    idiv bl
    and ah,ah
    jne shuffle.check
    mov ah,bl
shuffle.check:
    mov rsi,rdi
    mov rcx,r8
shuffle.checknext:
    lodsb
    and al,al
    je shuffle.storecard
    cmp al,ah
    je shuffle.tryagain
    loop shuffle.checknext
shuffle.storecard:
    dec rsi
    mov byte ptr [rsi],ah
    jmp shuffle.newcard
shuffle.endshuffling:
    ret
