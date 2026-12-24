# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  George Marsaglia's xorshift demonstration with per-draw seeds.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "../histogram.inc"

    .section .text

# Function:     initialize
# Input:        None.
# Output:       No persistent generator state for this demonstration.
# Clobbers:     None.
    .type   initialize, @function
initialize:
    ret
    .size   initialize, .-initialize

# Function:     next_word
# Input:        No arguments. Use a new timestamp for every draw.
# Output:       rax = shifted and combined 64-bit value.
# Clobbers:     rdx, flags.
    .type   next_word, @function
next_word:
    .ifdef  fixture
    movabsq $0xfedcba9876543210, %rax
    addq    tick(%rip), %rax
    incq    tick(%rip)
    .else
    rdtsc
    rolq    $32, %rdx
    orq     %rdx, %rax
    .endif
    movq    %rax, %rdx
    shlq    $13, %rax
    xorq    %rdx, %rax
    movq    %rax, %rdx
    shrq    $17, %rax
    xorq    %rdx, %rax
    movq    %rax, %rdx
    shlq    $5, %rax
    xorq    %rdx, %rax
    ret
    .size   next_word, .-next_word

    .ifdef  fixture
    .section .bss
    .balign 8
tick:
    .skip   8
    .endif
