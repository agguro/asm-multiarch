# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Rotate 1010 to 0101. Break at inspect_result to see
#               the binary value before the message write replaces rax.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    SYS_EXIT, 60
    .section .rodata
.Lmessage:
    .ascii  "This program must be viewed in a debugger.\n"
    .equ    MESSAGE_SIZE, .-.Lmessage

    .section .text

# Function:     _start
# Input:        Linux process entry. No arguments.
# Output:       Exit 0 after writing the hint, 1 on write error.
# Clobbers:     Process registers and flags. No return.
    .global _start
    .type   _start, @function
_start:
    movl    $10, %edi
    call    Rotatenbitsleft
inspect_result:
    movl    $1, %edi
    leaq    .Lmessage(%rip), %rsi
    movl    $MESSAGE_SIZE, %edx
    call    write_span
    xorl    %edi, %edi
    testq   %rax, %rax
    sets    %dil
    movl    $SYS_EXIT, %eax
    syscall
    .size   _start, .-_start

# Function:     Rotatenbitsleft
# Input:        rdi = unsigned value, ignoring leading zero bits.
# Output:       rax = significant bits rotated left once, zero for zero.
# Clobbers:     SysV volatile registers and flags. The tail jump preserves
#               the historical debugger symbol and the caller's stack.
    .global Rotatenbitsleft
    .type   Rotatenbitsleft, @function
Rotatenbitsleft:
    jmp     rotateLeft@PLT
    .size   Rotatenbitsleft, .-Rotatenbitsleft

    .section .note.GNU-stack,"",@progbits
