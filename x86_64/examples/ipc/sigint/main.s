# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Restart a line read after the SIGINT handler returns.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================
# GNU General Public License version 3. 64-bit version dated 28 August 2014.
# Based on Beej's Guide to IPC, http://beej.us/guide/bgipc/output/html/multipage/signals.html#catchsig

    .equ    SYS_read, 0
    .equ    SYS_exit, 60
    .equ    SIGINT, 2
    .equ    SA_RESTART, 0x10000000
    .equ    capacity, 200
    .equ    EINTR, 4

    .section .rodata
prompt:
    .ascii  "Enter a string:\n"
    .equ    prompt_len, .-prompt
answer:
    .ascii  "You entered: "
    .equ    answer_len, .-answer
notice:
    .ascii  "\nAhhh! SIGINT!\n"
    .equ    notice_len, .-notice
failure:
    .ascii  "sigaction error, terminating program.\n"
    .equ    failure_len, .-failure
interrupted:
    .ascii  "Interrupted system call\n"
    .equ    interrupted_len, .-interrupted

    .section .bss
buffer:
    .skip   capacity

    .section .text
    .global _start
    .type   _start, @function
_start:
    movl    $SIGINT, %edi
    leaq    handler(%rip), %rsi
    movl    $SA_RESTART, %edx
    call    install_signal
    testq   %rax, %rax
    js      .Lerror
    movl    $1, %edi
    leaq    prompt(%rip), %rsi
    movl    $prompt_len, %edx
    call    write_span
    testq   %rax, %rax
    js      .Lbad
    leaq    buffer(%rip), %r12
    xorl    %ebx, %ebx
.Lread:
    movl    $SYS_read, %eax
    xorl    %edi, %edi
    leaq    (%r12,%rbx), %rsi
    movl    $1, %edx
    syscall
    cmpq    $-EINTR, %rax
    je      .Linterrupted
    testq   %rax, %rax
    js      .Lbad
    jz      .Leof
    cmpb    $10, (%rsi)
    je      .Lanswer
    cmpl    $capacity-1, %ebx           # Drain excess through the final slot
    jae     .Lread
    incl    %ebx
    jmp     .Lread
.Leof:
    testl   %ebx, %ebx
    jz      .Lok
.Lanswer:
    movb    $10, (%r12,%rbx)
    incl    %ebx
    movl    $1, %edi
    leaq    answer(%rip), %rsi
    movl    $answer_len, %edx
    call    write_span
    testq   %rax, %rax
    js      .Lbad
.Lecho:
    movl    $1, %edi
    movq    %r12, %rsi
    movl    $1, %edx
    call    write_span
    testq   %rax, %rax
    js      .Lbad
    incq    %r12
    decl    %ebx
    jnz     .Lecho
.Lok:
    xorl    %edi, %edi
    jmp     .Lexit
.Linterrupted:
    leaq    interrupted(%rip), %rsi
    movl    $interrupted_len, %edx
    jmp     .Lreport
.Lerror:
    leaq    failure(%rip), %rsi
    movl    $failure_len, %edx
.Lreport:
    movl    $2, %edi
    call    write_span
.Lbad:
    movl    $1, %edi
.Lexit:
    movl    $SYS_exit, %eax
    syscall
    .size   _start, .-_start

# Function:     handler
# Input:        edi = SIGINT.
# Output:       Print a notice before returning through rt_sigreturn.
# Clobbers:     Volatile registers restored by the kernel on return.
    .type   handler, @function
handler:
    subq    $8, %rsp
    movl    $1, %edi
    leaq    notice(%rip), %rsi
    movl    $notice_len, %edx
    call    write_span
    addq    $8, %rsp
    testq   %rax, %rax
    js      .Lbad
    ret
    .size   handler, .-handler

    .section .note.GNU-stack,"",@progbits
