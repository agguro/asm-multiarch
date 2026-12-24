# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Debugger demonstration of the Josephus problem for ten people.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    STDOUT, 1
    .equ    SYS_exit, 60

    .section .rodata
.Lmessage:
    .ascii  "This program must be viewed in a debugger.\n"
    .equ    MESSAGE_BYTES, .-.Lmessage

    .section .text

# Function:     _start
# Input:        Linux process entry, stack aligned, no arguments needed.
# Output:       At survivor_ready, rax = 5. Exit zero or one on write failure.
# Clobbers:     Volatile registers and flags; no return.
    .global _start
    .type   _start, @function
_start:
    .cfi_startproc
    .cfi_undefined %rip
    movl    $10, %edi
    call    rotateLeft
survivor_ready:
    movl    $STDOUT, %edi
    leaq    .Lmessage(%rip), %rsi
    movl    $MESSAGE_BYTES, %edx
    call    write_span
    xorl    %edi, %edi
    testq   %rax, %rax
    sets    %dil
    movl    $SYS_exit, %eax
    syscall
    .cfi_endproc
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
