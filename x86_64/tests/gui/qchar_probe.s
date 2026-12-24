# =============================================================================
# Project:      asm-linux-maintenance
# File:         qchar_probe.s
# Description:  Seed the register bits outside the C return type.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text
# Function:     _start
# Input:        None.
# Output:       Exit 0 for an exact partial-register update or 1 on mismatch.
# Clobbers:     Process registers and flags. No return.
    .global _start
    .type   _start, @function
_start:
    movabsq $0xabcdef012345ffff, %rax
    call    setunicode
    movabsq $0xabcdef0123450047, %rcx
    xorl    %edi, %edi
    cmpq    %rcx, %rax
    setne   %dil
    movl    $60, %eax                   # Linux exit
    syscall
    .size   _start, .-_start
    .section .note.GNU-stack,"",@progbits
