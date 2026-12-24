# Source: nasm-archive/examples/interprocess-communication/threads.asm
# description:  Pure assembly, library-free Linux threading demo
.intel_syntax noprefix
.code64

.section .bss
__base.bss:

.section .data
__base.data:
count:
    .quad 100000
hello:
    .ascii "Hello from \033[93;1mmain!\033[0m\n\000"
hello1:
    .ascii "Hello from \033[91;1mthread 1!!\033[0m\n\000"
hello2:
    .ascii "Hello from \033[96;1mthread 2!!\033[0m\n\000"

.section .text
__base.text:
.global _start
_start:
    mov rdi, OFFSET FLAT:threadfn1
    call thread_create
    mov rdi, OFFSET FLAT:threadfn2
    call thread_create
_start.loop:
    call check_count
    mov rdi, OFFSET FLAT:hello
    call puts
    mov rdi, 0
    jmp _start.loop
threadfn1:
    call check_count
    mov rdi, OFFSET FLAT:hello1
    call puts
    jmp threadfn1
threadfn2:
    call check_count
    mov rdi, OFFSET FLAT:hello2
    call puts
    jmp threadfn2
check_count:
    mov rax, -1
    lock xadd [count], rax
    jl check_count.exit
    ret
check_count.exit:
    xor rdi, rdi
    mov eax, 60
    syscall
puts:
    mov rsi, rdi
    mov rdx, -1
puts.count:
    inc rdx
    cmp byte ptr [rsi + rdx], 0
    jne puts.count
    mov edi, 1
    mov eax, 1
    syscall
    ret
thread_create:
    push rdi
    call stack_create
    lea rsi, [rax + (4096 * 1024) - 8]
    pop qword ptr [rsi]
    mov rdi, 0x00000100|0x00000200|0x00000400|0x00000800|0x00008000|0x00010000|0x80000000
    mov eax, 56
    syscall
    ret
stack_create:
    xor r8,r8
    dec r8
    xor r9,r9
    mov r10d, 0x20 | 0x02 | 0x0100
    mov edx, 0x2 | 0x1
    mov rsi, (4096 * 1024)
    xor rdi, rdi
    mov eax, 9
    syscall
    ret
