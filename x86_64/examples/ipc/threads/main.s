# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Share an atomic line budget among three raw Linux threads.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================
# Source http://nullprogram.com/blog/2015/05/15/

    .equ    SYS_mmap, 9
    .equ    SYS_clone, 56
    .equ    SYS_exit, 60
    .equ    SYS_exit_group, 231
    .equ    stack_size, 4096*1024
    .equ    map_flags, 0x122            # Private, anonymous, grows down
    .equ    prot_rw, 3
    .equ    share, 0xf00                # VM, FS, FILES, SIGHAND
    .equ    clone_flags, share|0x80018000 # IO, THREAD, PARENT

    .section .data
    .balign 8
count:
    .quad   100000
ready:
    .long   0

    .section .rodata
leader:
    .asciz  "Hello from \033[93;1mmain!\033[0m\n"
first:
    .asciz  "Hello from \033[91;1mthread 1!!\033[0m\n"
second:
    .asciz  "Hello from \033[96;1mthread 2!!\033[0m\n"

    .section .text
    .global _start
    .type   _start, @function
_start:
    leaq    threadfn1(%rip), %rdi
    call    thread_create
    testq   %rax, %rax
    js      .Lbad
    leaq    threadfn2(%rip), %rdi
    call    thread_create
    testq   %rax, %rax
    js      .Lbad
    leaq    leader(%rip), %r12
    jmp     .Lstart
threadfn1:
    leaq    first(%rip), %r12
    jmp     .Lstart
threadfn2:
    leaq    second(%rip), %r12
.Lstart:
    movq    %r12, %rdi
    call    strlen
    movq    %rax, %r13
    # Reserve one line each before competing for the rest. No ordering
    # between threads is assumed even on a single logical processor.
    lock decq count(%rip)
    lock incl ready(%rip)
.Lbarrier:
    cmpl    $3, ready(%rip)
    je      .Lprint
    pause
    jmp     .Lbarrier
.Lprint:
    movl    $1, %edi
    movq    %r12, %rsi
    movq    %r13, %rdx
    call    write_span
    testq   %rax, %rax
    js      .Lbad
    movq    $-1, %rax
    lock xaddq %rax, count(%rip)        # Flags describe the new count
    jge     .Lprint
    xorl    %edi, %edi
    movl    $SYS_exit, %eax             # Only this thread has finished
    syscall
.Lbad:
    movl    $1, %edi
    movl    $SYS_exit_group, %eax       # Also release any waiting peers
    syscall
    .size   _start, .-_start

# Function:     thread_create
# Input:        rdi = nonreturning entry expecting a 16-byte aligned stack.
# Output:       rax = thread ID or negative errno in the parent. The child
#               returns through the synthetic address on its new mapping.
# Clobbers:     SysV caller-saved registers and flags. No private TLS.
    .type   thread_create, @function
thread_create:
    pushq   %rdi
    xorl    %edi, %edi
    movl    $stack_size, %esi
    movl    $prot_rw, %edx
    movl    $map_flags, %r10d
    movq    $-1, %r8
    xorl    %r9d, %r9d
    movl    $SYS_mmap, %eax
    syscall
    popq    %rdi
    testq   %rax, %rax
    js      .Lreturn
    leaq    stack_size-8(%rax), %rsi
    movq    %rdi, (%rsi)
    movl    $clone_flags, %edi
    xorl    %edx, %edx
    xorl    %r10d, %r10d
    xorl    %r8d, %r8d
    movl    $SYS_clone, %eax
    syscall
.Lreturn:
    ret
    .size   thread_create, .-thread_create

    .section .note.GNU-stack,"",@progbits
