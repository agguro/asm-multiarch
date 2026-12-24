# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  George Marsaglia's congruential generator with quadword state.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "../histogram.inc"

    .section .bss
    .balign 8
seed:
    .skip   8

    .section .text

# Function:     initialize
# Input:        None. Read the timestamp once before sampling.
# Output:       Store the full 64-bit seed.
# Clobbers:     rax, rdx, flags.
    .type   initialize, @function
initialize:
    .ifdef  fixture
    movabsq $0xfedcba9876543210, %rax
    .else
    rdtsc
    rolq    $32, %rdx
    orq     %rdx, %rax
    .endif
    movq    %rax, seed(%rip)
    ret
    .size   initialize, .-initialize

# Function:     next_word
# Input:        Initialized seed in memory.
# Output:       rax and seed = (69069 * old seed + 362437) modulo 2^64.
# Clobbers:     rdx, flags.
    .type   next_word, @function
next_word:
    movq    seed(%rip), %rax
    movl    $69069, %edx
    mulq    %rdx                        # Discard the upper half of the product
    addq    $362437, %rax
    movq    %rax, seed(%rip)
    ret
    .size   next_word, .-next_word
