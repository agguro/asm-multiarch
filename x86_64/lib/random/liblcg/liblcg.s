# =============================================================================
# Project:      asm-linux-maintenance
# File:         liblcg.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Marsaglia congruential recurrence returning the high dword.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "../seed.inc"

# Function:     get_random_number
# Input:        Process-local seed.
# Output:       eax = upper 32 bits of the updated 64-bit seed.
# Clobbers:     rdx, flags.
    .global get_random_number
    .type   get_random_number, @function
get_random_number:
    movq    seed(%rip), %rax
    .ifdef  full_product
    movl    $69069, %edx                # Keep the caller's rbx intact
    mulq    %rdx
    .else
    imulq   $69069, %rax, %rax
    .endif
    addq    $362437, %rax
    movq    %rax, seed(%rip)            # Retain low half for the next draw
    shrq    $32, %rax
    ret
    .size   get_random_number, .-get_random_number

    .section .note.GNU-stack,"",@progbits
