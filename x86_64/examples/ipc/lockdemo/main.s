# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Acquire a blocking read or write lock on a local fixture.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================
# Source http://beej.us/guide/bgipc/output/html/multipage/flocking.html

    .equ    SYS_open, 2
    .equ    SYS_close, 3
    .equ    SYS_exit, 60
    .equ    SYS_fcntl, 72
    .equ    F_SETLK, 6
    .equ    F_SETLKW, 7
    .equ    F_RDLCK, 0
    .equ    F_WRLCK, 1
    .equ    F_UNLCK, 2
    .equ    EINTR, 4
    .equ    open_flags, 0x20002         # O_NOFOLLOW | O_RDWR

    .section .rodata
filename:
    .ifdef  subtree
    .asciz  "lockdemo.c"
    .else
    .asciz  "lockdemo.lock"
    .endif
prompt:
    .ascii  "Press <RETURN> to try to get lock: "
    .equ    prompt_len, .-prompt
trying:
    .ascii  "Trying to get lock..."
    .equ    trying_len, .-trying
acquired:
    .ascii  "got lock\nPress <RETURN> to release lock: "
    .equ    acquired_len, .-acquired
unlocked:
    .ascii  "unlocked\n"
    .equ    unlocked_len, .-unlocked
open_error:
    .ascii  "::open error\n"
    .equ    open_len, .-open_error
lock_error:
    .ascii  "::fcntl error\n"
    .equ    lock_len, .-lock_error

    .section .data
    .balign 8
record:
    .short  F_WRLCK, 0                  # l_type, l_whence = SEEK_SET
    .long   0                           # Align off_t
    .quad   0, 0                        # From byte zero through future EOF
    .long   0, 0                        # l_pid ignored for SETLK, trailing padding
key:
    .byte   0

    .macro  display label
    movl    $1, %edi
    leaq    \label(%rip), %rsi
    movl    $\label\()_len, %edx
    call    write_span
    testq   %rax, %rax
    js      .Lbad
    .endm
    .macro  enter
    xorl    %edi, %edi
    leaq    key(%rip), %rsi
    movl    $1, %edx
    call    read_exact
    testq   %rax, %rax
    jnz     .Lbad
    .endm

    .section .text
    .global _start
    .type   _start, @function
_start:
    cmpq    $1, (%rsp)
    jbe     .Lopen
    movw    $F_RDLCK, record(%rip)      # Any argument selects a shared lock
.Lopen:
    leaq    filename(%rip), %rdi
    movl    $open_flags, %esi
    movl    $SYS_open, %eax
    syscall
    testq   %rax, %rax
    js      .Lopen_error
    movl    %eax, %ebx
    display prompt
    enter
    display trying
    movl    $F_SETLKW, %esi
    call    change_lock
    js      .Llock_error
    display acquired
    enter
    movw    $F_UNLCK, record(%rip)
    movl    $F_SETLK, %esi
    call    change_lock
    js      .Llock_error
    movl    %ebx, %edi
    movl    $SYS_close, %eax
    syscall
    testq   %rax, %rax
    js      .Lbad
    display unlocked
    xorl    %edi, %edi
    jmp     .Lexit
.Lopen_error:
    leaq    open_error(%rip), %rsi
    movl    $open_len, %edx
    jmp     .Lreport
.Llock_error:
    leaq    lock_error(%rip), %rsi
    movl    $lock_len, %edx
.Lreport:
    movl    $2, %edi
    call    write_span
.Lbad:
    movl    $1, %edi                    # Process exit also releases any lock
.Lexit:
    movl    $SYS_exit, %eax
    syscall
    .size   _start, .-_start

# Function:     change_lock
# Input:        ebx = descriptor, esi = fcntl command, record set by caller.
# Output:       rax = syscall result, SF set on failure.
# Clobbers:     rax, rcx, rdi, rdx, r11, flags.
    .type   change_lock, @function
change_lock:
    movl    %ebx, %edi
    leaq    record(%rip), %rdx
.Lretry:
    movl    $SYS_fcntl, %eax
    syscall
    cmpq    $-EINTR, %rax
    je      .Lretry
    testq   %rax, %rax
    ret
    .size   change_lock, .-change_lock

    .section .note.GNU-stack,"",@progbits
