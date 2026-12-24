# =============================================================================
# Project:      asm-linux-maintenance
# File:         static.s
# Source:       nasm-archive/examples/libraries/static/static.asm
# Description:  Write the archive demonstration greeting with one syscall.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    SYS_write, 1
    .equ    STDOUT_FILENO, 1
    .section .rodata
.Lmessage:
    .ascii  "hello, you are in the static library\n"
    .equ    LENGTH, .-.Lmessage

    .section .text

# Function:     writestring
# Input:        None. Uses the caller's standard output descriptor.
# Output:       rax = bytes written or a negative Linux error number.
# Clobbers:     rax, rdi, rsi, rdx, rcx, r11 and flags.
    .global writestring
    .type   writestring, @function
writestring:
    movl    $LENGTH, %edx
    leaq    .Lmessage(%rip), %rsi
    movl    $STDOUT_FILENO, %edi
    movl    $SYS_write, %eax
    syscall
    ret
    .size   writestring, .-writestring

    .section .note.GNU-stack,"",@progbits
