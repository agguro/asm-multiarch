# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Animate three independent counters with fork and wait4.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    SYS_fork, 57
    .equ    SYS_exit, 60
    .equ    SYS_getpid, 39
    .equ    SYS_nanosleep, 35
    .equ    EINTR, 4

    .section .rodata
clear:
    .ascii  "\033[H\033[2J\033[?25l"
    .equ    clear_len, .-clear
waiting:
    .ascii  "\033[H\033[30C(waiting for children to finish)\033[H"
    .equ    waiting_len, .-waiting
finished:
    .ascii  "\033[H\033[30CAll children are done, program terminated.\033[H\033[3B\033[?25h"
    .equ    finished_len, .-finished
error:
    .ascii  "\033[?25hAn error occurred\n"
    .equ    error_len, .-error

    .macro  message label
    leaq    \label(%rip), %rsi
    movl    $\label\()_len, %edx
    movl    $1, %edi
    call    write_span
    testq   %rax, %rax
    .endm

    .section .data
    .equ    iterations, 0
    .equ    delay, 8
    .equ    fast_delay, 24
    .equ    text, 40
    .macro  process name, row, ticks, seconds, nanos, fast
    .quad   \ticks, \seconds, \nanos, 0, \fast
    .if     \row
    .ascii  "\033[H\033[\row\()B"
    .else
    .ascii  "\033[H\033[1G"
    .endif
    .ascii  "\name: [PID: "
    .fill   20, 1, 32
    .ascii  "] 0   \033[H"
    .endm

    .balign 8
Parent:
    process Parent, 0, 15, 1, 0, 2000000
    .equ    line_len, .-Parent-text
    .equ    digit, text+line_len-7
    .balign 8
Child1:
    process Child1, 1, 21, 0, 500000000, 1000000
    .balign 8
Child2:
    process Child2, 2, 15, 2, 0, 4000000

    .section .bss
remaining:
    .skip   16

    .section .text
    .global _start
    .type   _start, @function
_start:
    movl    $delay, %ebp
    cmpq    $2, (%rsp)
    jne     .Lbegin
    movq    16(%rsp), %rax
    cmpw    $0x662d, (%rax)             # -f scales all intervals by 1/500
    jne     .Lbegin
    cmpb    $0, 2(%rax)
    jne     .Lbegin
    movl    $fast_delay, %ebp
.Lbegin:
    xorl    %r14d, %r14d                # Children remaining to reap
    xorl    %r15d, %r15d                # Accumulated failure
    message clear
    js      .Lerror
    leaq    Child1(%rip), %r12
    movl    $SYS_fork, %eax
    syscall
    testq   %rax, %rax
    js      .Lfailed
    jz      .Lchild
    incl    %r14d
    leaq    Child2(%rip), %r12
    movl    $SYS_fork, %eax
    syscall
    testq   %rax, %rax
    js      .Lfailed
    jz      .Lchild
    incl    %r14d
    leaq    Parent(%rip), %r12
    call    counter
    testl   %eax, %eax
    jnz     .Lfailed
    message waiting
    jns     .Lwait
.Lfailed:
    movl    $1, %r15d
.Lwait:
    testl   %r14d, %r14d
    jz      .Lcheck
    movq    $-1, %rdi
    call    wait_child
    testq   %rax, %rax
    js      .Lerror
    orl     %edx, %r15d
    decl    %r14d
    jmp     .Lwait
.Lcheck:
    testl   %r15d, %r15d
    jnz     .Lerror
    message finished
    js      .Lerror
    xorl    %edi, %edi
    jmp     .Lexit
.Lchild:
    call    counter
    movl    %eax, %edi
    jmp     .Lexit
.Lerror:
    message error
    movl    $1, %edi
.Lexit:
    movl    $SYS_exit, %eax
    syscall
    .size   _start, .-_start

# Function:     counter
# Input:        r12 = private process record, rbp = delay field offset.
# Output:       eax = 0 on success or 1 on failure. Updates the PID and digit.
# Clobbers:     SysV caller-saved registers and flags.
    .type   counter, @function
counter:
    pushq   %rbx
    movl    $SYS_getpid, %eax
    syscall
    leaq    digit-3(%r12), %rdi         # Cache PID once, right-justified
    movl    $10, %ecx
    std
.Ldecimal:
    xorl    %edx, %edx
    idivq   %rcx
    xchgq   %rax, %rdx
    orb     $'0', %al
    stosb
    xchgq   %rax, %rdx
    testq   %rax, %rax
    jnz     .Ldecimal
    cld
    movq    iterations(%r12), %rbx
.Ltick:
    leaq    text(%r12), %rsi
    movl    $line_len, %edx
    movl    $1, %edi
    call    write_span
    testq   %rax, %rax
    js      .Lbad
    testq   %rbx, %rbx
    jz      .Lok
    leaq    (%r12,%rbp), %rdi
.Lsleep:
    leaq    remaining(%rip), %rsi
    movl    $SYS_nanosleep, %eax
    syscall
    movq    %rsi, %rdi
    cmpq    $-EINTR, %rax
    je      .Lsleep
    testq   %rax, %rax
    js      .Lbad
    xorb    $1, digit(%r12)
    decq    %rbx
    jnz     .Ltick
    movl    $0x656e6f64, digit(%r12)    # done
    jmp     .Ltick
.Lbad:
    movl    $1, %eax
    jmp     .Lreturn
.Lok:
    xorl    %eax, %eax
.Lreturn:
    popq    %rbx
    ret
    .size   counter, .-counter

    .section .note.GNU-stack,"",@progbits
