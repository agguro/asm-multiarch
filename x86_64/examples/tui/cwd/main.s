# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Grow a private program-break buffer until getcwd succeeds.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "linux/cwd.inc"
    .equ    SYS_exit, 60
    .equ    STDOUT, 1
    .equ    STDERR, 2
    .if     ARCHIVE
    .equ    STEP, 16
    .else
    .equ    STEP, 64
    .endif

    .section .rodata
.Lmemory:
    .ascii  "Error: out of memory\n"
    .equ    MEMORY_LEN, .-.Lmemory
.Lpath:
    .ascii  "Error: getcwd failed\n"
    .equ    PATH_LEN, .-.Lpath
.Lnewline:
    .byte   10

    .section .text

# Function:     _start
# Input:        Linux process entry, no arguments. Sole owner of the break.
# Output:       Current directory on stdout; exit zero or one on failure.
# Clobbers:     Process state, no caller. r12 tracks the original break.
    .global _start
    .type   _start, @function
_start:
    .cfi_startproc
    .cfi_undefined %rip
    cwd_acquire STEP, .Lno_memory, .Lpath_error

    .if     !ARCHIVE
    movq    %r12, %rdi
    call    strlen                       # Subtree excludes the kernel's NUL
    .endif
    movq    %rax, %rdx                   # Archive keeps the inclusive byte count
    movq    %r12, %rsi
    movl    $STDOUT, %edi
    call    write_span
    testq   %rax, %rax
    js      .Lfailed
    leaq    .Lnewline(%rip), %rsi
    movl    $1, %edx
    movl    $STDOUT, %edi
    call    write_span
    testq   %rax, %rax
    js      .Lfailed
    xorl    %r14d, %r14d
    jmp     .Lrelease
.Lno_memory:
    leaq    .Lmemory(%rip), %rsi
    movl    $MEMORY_LEN, %edx
    jmp     .Lreport
.Lpath_error:
    leaq    .Lpath(%rip), %rsi
    movl    $PATH_LEN, %edx
.Lreport:
    movl    $STDERR, %edi
    call    write_span
.Lfailed:
    movl    $1, %r14d
.Lrelease:
    cwd_release
.Lexit:
    movl    %r14d, %edi
    movl    $SYS_exit, %eax
    syscall
    .cfi_endproc
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
