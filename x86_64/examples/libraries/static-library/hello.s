# =============================================================================
# Project:      asm-linux-maintenance
# File:         hello.s
# Source:       x86_64/examples/tui/basics/static-library/hello.asm
# Description:  Resolve two callable assembly symbols from a static archive.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .rodata
.Lmessage:
    .ascii  "Hello world!\n"
    .equ    LENGTH, .-.Lmessage

    .section .text

# Function:     _start
# Input:        None.
# Output:       Exit 0 after the greeting or 1 on a failed or short write.
# Clobbers:     Process registers and flags. No return.
    .global _start
    .type   _start, @function
_start:
    leaq    .Lmessage(%rip), %rsi
    movl    $LENGTH, %edx
    call    WriteString
    cmpq    $LENGTH, %rax
    jne     .Lfailed
    xorl    %edi, %edi
    call    Exit
.Lfailed:
    movl    $1, %edi
    movl    $60, %eax                   # Exit in the archive always returns zero status
    syscall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
