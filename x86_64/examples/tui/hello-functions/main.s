# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Call a separately assembled stdout function at process entry.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    SYS_exit, 60

    .section .rodata
.Lmessage:
    .ascii  "Hello world!\n"
    .equ    LENGTH, .-.Lmessage

    .section .text

# Function:     _start
# Input:        Linux process entry, stack aligned, no arguments.
# Output:       Exit zero after printing the message, one on output failure.
# Clobbers:     Volatile registers and flags. No return.
    .global _start
    .type   _start, @function
_start:
    .cfi_startproc
    .cfi_undefined %rip
    leaq    .Lmessage(%rip), %rdi
    movl    $LENGTH, %esi
    call    print                        # Pointer and count, not syscall order
    xorl    %edi, %edi
    cmpq    $LENGTH, %rax
    setne   %dil
    movl    $SYS_exit, %eax
    syscall
    .cfi_endproc
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
