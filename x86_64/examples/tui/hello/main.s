# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Minimal direct Linux write and exit from process entry.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    STDOUT, 1
    .equ    SYS_write, 1
    .equ    SYS_exit, 60

    .section .rodata
.Lmessage:
    .ascii  "Hello world!\n"
    .equ    LENGTH, .-.Lmessage

    .section .text

# Function:     _start
# Input:        Linux process entry, no arguments or runtime required.
# Output:       Exit zero after writing the entire message or one otherwise.
# Clobbers:     rax, rdi, rsi, rdx, rcx, r11, flags. No return.
    .global _start
    .type   _start, @function
_start:
    .cfi_startproc
    .cfi_undefined %rip
    movl    $STDOUT, %edi
    leaq    .Lmessage(%rip), %rsi        # No absolute address in executable code
    movl    $LENGTH, %edx
    movl    $SYS_write, %eax
    syscall
    xorl    %edi, %edi
    cmpq    $LENGTH, %rax                # A short write is not a full greeting
    setne   %dil
    movl    $SYS_exit, %eax
    syscall
    .cfi_endproc
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
