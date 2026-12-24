# =============================================================================
# Project:      asm-linux-maintenance
# File:         pipeline.inc
# Description:  Connect ls to wc -l with a supervised anonymous pipe.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================
# GNU General Public License version 3. Original 64-bit version 24 August 2014.
# Based on Beej's Guide to IPC, http://beej.us/guide/bgipc/output/html/multipage/pipes.html

    .equ    SYS_dup2, 33
    .equ    SYS_execve, 59
    .section .rodata
list:
    .asciz  "/bin/ls"
count:
    .asciz  "/usr/bin/wc"
lines:
    .asciz  "-l"
exec_error:
    .ascii  "execve error\n"
    .equ    exec_len, .-exec_error
pipe_error:
    .ascii  "pipe error\n"
    .equ    pipe_len, .-pipe_error
fork_error:
    .ascii  "fork error\n"
    .equ    fork_len, .-fork_error

    .section .text
    .global _start
    .type   _start, @function
_start:
    open_pipe
    movl    $SYS_fork, %eax
    syscall
    testq   %rax, %rax
    js      .Lfork_error
    jz      .Llist
    movq    %rax, %r12
    movl    $SYS_fork, %eax
    syscall
    testq   %rax, %rax
    js      .Lsecond_error
    jz      .Lcount
    movq    %rax, %r13
    close_end reader
    close_end writer
    movq    %r12, %rdi
    call    wait_child
    movl    %edx, %ebx
    testq   %rax, %rax
    jns     .Lsecond
    movl    $1, %ebx
.Lsecond:
    movq    %r13, %rdi
    call    wait_child
    testq   %rax, %rax
    js      .Lbad
    orl     %ebx, %edx
    jnz     .Lbad
    jmp     .Lok
.Lsecond_error:
    close_end reader
    close_end writer
    movq    %r12, %rdi
    call    wait_child
    jmp     .Lfork_error
.Llist:
    close_end reader
    movl    writer(%rip), %edi
    movl    $1, %esi
    leaq    list(%rip), %r12
    pushq   $0
    movq    %rsp, %rdx                  # Empty envp shares the argv terminator
    jmp     .Lredirect
.Lcount:
    close_end writer
    movl    reader(%rip), %edi
    xorl    %esi, %esi
    leaq    count(%rip), %r12
    pushq   $0
    movq    %rsp, %rdx
    leaq    lines(%rip), %rax
    pushq   %rax
.Lredirect:
    pushq   %r12
    cmpl    %esi, %edi
    je      .Lexec
    movl    $SYS_dup2, %eax
    syscall
    testq   %rax, %rax
    js      .Lexec_error
    movl    $SYS_close, %eax
    syscall
.Lexec:
    movq    %r12, %rdi
    movq    %rsp, %rsi
    movl    $SYS_execve, %eax
    syscall
.Lexec_error:
    andq    $-16, %rsp
    movl    $2, %edi
    send    exec_error, exec_len
    jmp     .Lbad
