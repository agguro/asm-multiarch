# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Return the fixed logo.png attachment from a trusted directory.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "linux/file.inc"
    .equ    SYS_read, 0
    .equ    SYS_brk, 12
    .equ    SYS_exit, 60
    .equ    EINTR, 4
    .equ    O_NOFOLLOW, 0x20000
    .equ    O_NONBLOCK, 0x800
    .equ    STAT_mode, 24
    .equ    S_IFMT, 0xf000
    .equ    S_IFREG, 0x8000

    .section .bss
    .balign 8
metadata:
    .skip   STAT_bytes

    .macro  filename
    .ifdef  subdirectory
    .ascii  "downloads/"
    .endif
    .ascii  "logo.png"
    .endm

    .section .rodata
path:
    filename
    .byte   0
header:
    .ascii  "Content-type: application/octet-stream\n"
    .ascii  "Content-Disposition: attachment; filename=\"logo.png\"\n\n"
    .equ    header_len, .-header
missing:
    .ascii  "Content-type: text/html\n\n<span>the file was not found</span>\n"
    .equ    missing_len, .-missing
diagnostic:
    .ascii  "[downloadfile] $[CGIROOT]/"
    filename
    .ascii  " not found error\n"
    .equ    diagnostic_len, .-diagnostic
memory:
    .ascii  "[downloadfile error] out of memory error\n"
    .equ    memory_len, .-memory
failed:
    .ascii  "Content-type: text/html\n\nError 500: Internal Server Error\n"
    .equ    failed_len, .-failed
read_error:
    .ascii  "[downloadfile error] incomplete file\n"
    .equ    read_error_len, .-read_error

    .macro  send label, descriptor
    leaq    \label(%rip), %rsi
    movl    $\label\()_len, %edx
    movl    $\descriptor, %edi
    call    write_span
    .endm

    .section .text
    .global _start
    .type   _start, @function
_start:
    movl    $1, %ebx                    # Failure until both writes complete
    leaq    path(%rip), %rdi
    movl    $O_CLOEXEC|O_NOFOLLOW|O_NONBLOCK, %esi
    movl    $SYS_open, %eax
    syscall
    testq   %rax, %rax
    js      .Lmissing
    movq    %rax, %r12
    movq    %r12, %rdi
    leaq    metadata(%rip), %rsi
    movl    $SYS_fstat, %eax
    syscall
    testq   %rax, %rax
    js      .Lreject
    movl    metadata+STAT_mode(%rip), %eax
    andl    $S_IFMT, %eax
    cmpl    $S_IFREG, %eax
    jne     .Lreject
    movq    metadata+STAT_size(%rip), %r13
    testq   %r13, %r13
    js      .Lreject

    xorl    %edi, %edi
    movl    $SYS_brk, %eax
    syscall
    movq    %rax, %r14                  # Restore the original break after use
    movq    %rax, %rdi
    addq    %r13, %rdi
    jc      .Lmemory
    movl    $SYS_brk, %eax
    syscall
    cmpq    %rdi, %rax
    jne     .Lmemory

    movq    %r14, %rsi
    movq    %r13, %rdx
.Lread:
    testq   %rdx, %rdx
    jz      .Lcomplete
    movq    %r12, %rdi
    movl    $SYS_read, %eax
    syscall
    cmpq    $-EINTR, %rax
    je      .Lread
    testq   %rax, %rax
    jle     .Lshort                     # Never transmit an unread suffix
    addq    %rax, %rsi
    subq    %rax, %rdx
    jmp     .Lread
.Lcomplete:
    call    close_file
    testq   %rax, %rax
    js      .Lincomplete
    send    header, 1
    testq   %rax, %rax
    js      .Lrelease
    movq    %r14, %rsi
    movq    %r13, %rdx
    movl    $1, %edi
    call    write_span
    testq   %rax, %rax
    js      .Lrelease
    xorl    %ebx, %ebx
    jmp     .Lrelease
.Lshort:
    call    close_file
.Lincomplete:
    send    read_error, 2
    send    failed, 1
.Lrelease:
    movq    %r14, %rdi
    movl    $SYS_brk, %eax
    syscall
    cmpq    %r14, %rax
    je      .Lexit
    movl    $1, %ebx
    jmp     .Lexit
.Lmemory:
    call    close_file
    send    memory, 2
    send    failed, 1
    jmp     .Lexit
.Lreject:
    call    close_file
.Lmissing:
    send    diagnostic, 2
    send    missing, 1
.Lexit:
    movl    %ebx, %edi
    movl    $SYS_exit, %eax
    syscall
    .size   _start, .-_start

# Function:     close_file
# Input:        r12 = open logo descriptor.
# Output:       rax = Linux close status.
# Clobbers:     rdi, rcx, r11, flags.
    .type   close_file, @function
close_file:
    movq    %r12, %rdi
    movl    $SYS_close, %eax
    syscall
    ret
    .size   close_file, .-close_file

    .section .note.GNU-stack,"",@progbits
