# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  The archived CMake greeting using GNU as and a direct syscall.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    SYS_exit, 60

    .section .rodata
.Lmessage:
    .ascii  "Hello world\n"
    .equ    LENGTH, .-.Lmessage

    .section .text

# Function:     _start
# Input:        Linux process entry. No arguments or libraries.
# Output:       Exit 0 after a complete write, 1 on error or short output.
# Clobbers:     rax, rdi, rsi, rdx, rcx, r11, flags; no return.
    .global _start
    .type   _start, @function
_start:
    .cfi_startproc
    .cfi_undefined %rip
    xorl    %eax, %eax
    incl    %eax                         # Both SYS_write and stdout equal one
    movl    %eax, %edi
    leaq    .Lmessage(%rip), %rsi
    movl    $LENGTH, %edx
    syscall
    xorl    %edi, %edi
    cmpq    $LENGTH, %rax
    setne   %dil
    movl    $SYS_exit, %eax
    syscall
    .cfi_endproc
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
