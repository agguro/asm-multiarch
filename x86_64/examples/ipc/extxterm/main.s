# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Redirect stderr to a PTY discovered over a private FIFO.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================
# The ExtXTerm project credits Evan Teran's edb debugger.

    .equ    SYS_read, 0
    .equ    SYS_open, 2
    .equ    SYS_close, 3
    .equ    SYS_poll, 7
    .equ    SYS_dup2, 33
    .equ    SYS_fork, 57
    .equ    SYS_execve, 59
    .equ    SYS_exit, 60
    .equ    SYS_kill, 62
    .equ    SYS_unlink, 87
    .equ    SYS_mknod, 133
    .equ    fifo_mode, 010600
    .equ    fifo_flags, 0x80802         # O_CLOEXEC | O_NONBLOCK | O_RDWR
    .equ    tty_flags, 0x20101          # O_NOFOLLOW | O_NOCTTY | O_WRONLY

    .section .rodata
fifo:
    .asciz  "xterm_fifo"
tty:
    .asciz  "/usr/bin/tty"
xterm:
    .asciz  "/usr/bin/xterm"
face:
    .asciz  "-fa"
font:
    .asciz  "DejaVu Sans Mono"
size:
    .asciz  "-fs"
points:
    .asciz  "11"
hold:
    .asciz  "-hold"
title:
    .asciz  "-title"
name:
    .asciz  "TERMINAL"
execute:
    .asciz  "-e"
shell:
    .asciz  "/bin/sh"
option:
    .asciz  "-c"
script:
    .asciz  "/usr/bin/tty > xterm_fifo"
path:
    .asciz  "PATH=/bin:/usr/bin"
display_key:
    .ascii  "DISPLAY=:"
prefix:
    .ascii  "/dev/pts/"
    .equ    prefix_len, .-prefix
err_text:
    .ascii  "stderr: message received\n"
    .equ    err_len, .-err_text
out_text:
    .ascii  "stdout: message received\n"
    .equ    out_len, .-out_text

    .section .data
pollfd:
    .long   0
    .short  1, 0                        # POLLIN and revents
    .section .bss
buffer:
    .skip   64

    .macro  argument label
    leaq    \label(%rip), %rax
    pushq   %rax
    .endm

    .section .text
    .ifndef use_main
    .global _start
    .type   _start, @function
_start:
    movq    (%rsp), %rdi
    leaq    8(%rsp), %rsi
    call    main
    movl    %eax, %edi
    movl    $SYS_exit, %eax
    syscall
    .size   _start, .-_start
    .endif

# Function:     main
# Input:        edi = argc, rsi = argv. Run in a private empty directory.
# Output:       eax = 0 on success or 1 on error. Redirects standard error.
# Clobbers:     SysV caller-saved registers and flags.
    .global main
    .type   main, @function
main:
    pushq   %rbx
    pushq   %r12
    pushq   %r13
    pushq   %r14
    pushq   %r15
    xorl    %r14d, %r14d
    cmpl    $2, %edi
    jne     .Ldisplay
    movq    8(%rsi), %rax
    cmpw    $0x702d, (%rax)             # -p uses tty directly on an isolated PTY
    jne     .Lbad
    cmpb    $0, 2(%rax)
    jne     .Lbad
    jmp     .Lcreate
.Ldisplay:
    cmpl    $3, %edi
    jne     .Lbad
    movq    8(%rsi), %rax
    cmpw    $0x782d, (%rax)             # -x DISPLAY=:N selects xterm explicitly
    jne     .Lbad
    cmpb    $0, 2(%rax)
    jne     .Lbad
    movq    16(%rsi), %r14
    movq    %r14, %rsi
    leaq    display_key(%rip), %rdi
    movl    $9, %ecx
    repe cmpsb
    jne     .Lbad
.Lnumber:
    lodsb
    subb    $'0', %al
    cmpb    $9, %al
    ja      .Lbad
    cmpb    $0, (%rsi)
    jne     .Lnumber
.Lcreate:
    leaq    fifo(%rip), %rdi
    movl    $fifo_mode, %esi
    xorl    %edx, %edx
    movl    $SYS_mknod, %eax
    syscall
    testq   %rax, %rax
    js      .Lbad                       # Never reuse or remove a preexisting path
    movl    $fifo_flags, %esi
    movl    $SYS_open, %eax
    syscall
    testq   %rax, %rax
    js      .Lunlink_error
    movl    %eax, pollfd(%rip)
    movl    $SYS_fork, %eax
    syscall
    testq   %rax, %rax
    js      .Lclose_error
    jz      .Lchild
    movq    %rax, %r12
    movl    $1, %ebx
    leaq    pollfd(%rip), %rdi
    movl    $1, %esi
    movl    $3000, %edx
    movl    $SYS_poll, %eax
    syscall
    cmpq    $1, %rax
    jne     .Labort
    movl    pollfd(%rip), %edi
    leaq    buffer(%rip), %rsi
    movl    $64, %edx
    movl    $SYS_read, %eax
    syscall
    cmpq    $prefix_len+2, %rax
    jl      .Labort
    leaq    -1(%rsi,%rax), %r15
    cmpb    $10, (%r15)
    jne     .Labort
    movb    $0, (%r15)
    leaq    prefix(%rip), %rdi
    movl    $prefix_len, %ecx
    repe cmpsb
    jne     .Labort
.Ldigit:
    lodsb
    subb    $'0', %al
    cmpb    $9, %al
    ja      .Labort
    cmpq    %r15, %rsi
    jb      .Ldigit
    leaq    buffer(%rip), %rdi
    movl    $tty_flags, %esi
    movl    $SYS_open, %eax
    syscall
    testq   %rax, %rax
    js      .Labort
    movl    %eax, %edi
    movl    $2, %esi
    movl    $SYS_dup2, %eax
    syscall
    testq   %rax, %rax
    js      .Labort
    cmpl    $2, %edi
    je      .Lwrite
    movl    $SYS_close, %eax
    syscall
.Lwrite:
    movl    $2, %edi
    leaq    err_text(%rip), %rsi
    movl    $err_len, %edx
    call    write_span
    testq   %rax, %rax
    js      .Labort
    movl    $1, %edi
    leaq    out_text(%rip), %rsi
    movl    $out_len, %edx
    call    write_span
    testq   %rax, %rax
    js      .Labort
    xorl    %ebx, %ebx
    jmp     .Ljoin
.Labort:
    movq    %r12, %rdi
    movl    $9, %esi                    # Only the unreaped child created above
    movl    $SYS_kill, %eax
    syscall
.Ljoin:
    movq    %r12, %rdi
    call    wait_child
    testq   %rax, %rax
    js      .Lclose_error
    testl   %edx, %edx
    jz      .Lclose
.Lclose_error:
    movl    $1, %ebx
.Lclose:
    movl    pollfd(%rip), %edi
    movl    $SYS_close, %eax
    syscall
    jmp     .Lunlink
.Lunlink_error:
    movl    $1, %ebx
.Lunlink:
    leaq    fifo(%rip), %rdi
    movl    $SYS_unlink, %eax
    syscall
    testq   %rax, %rax
    js      .Lbad
    movl    %ebx, %eax
    jmp     .Lreturn
.Lbad:
    movl    $1, %eax
.Lreturn:
    popq    %r15
    popq    %r14
    popq    %r13
    popq    %r12
    popq    %rbx
    ret
.Lchild:
    pushq   $0
    testq   %r14, %r14
    jnz     .Lxterm
    movl    pollfd(%rip), %edi
    movl    $1, %esi
    movl    $SYS_dup2, %eax
    syscall
    testq   %rax, %rax
    js      .Lchild_error
    movq    %rsp, %rdx
    pushq   $0
    argument tty
    jmp     .Lexec
.Lxterm:
    argument path
    pushq   %r14
    movq    %rsp, %rdx
    pushq   $0
    argument script
    argument option
    argument shell
    argument execute
    argument name
    argument title
    argument hold
    argument points
    argument size
    argument font
    argument face
    argument xterm
.Lexec:
    movq    (%rsp), %rdi
    movq    %rsp, %rsi
    movl    $SYS_execve, %eax
    syscall
.Lchild_error:
    movl    $1, %edi
    movl    $SYS_exit, %eax
    syscall
    .size   main, .-main

    .section .note.GNU-stack,"",@progbits
