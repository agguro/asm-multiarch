# =============================================================================
# Project:      asm-linux-maintenance
# File:         generate_data.s
# Description:  Broadcast a binary32 value over an array with AVX2.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     generate_data
# Input:        rdi = output, rsi = count, xmm0 low float = value.
# Output:       Fill count floats, including any scalar tail.
# Clobbers:     rdi, rsi, rcx, ymm0, upper vector halves and flags.
    .global generate_data
    .type   generate_data, @function
    .balign 32
generate_data:
    vbroadcastss %xmm0, %ymm0
    movq    %rsi, %rcx
    shrq    $3, %rcx
    jz      .tail
.loop:
    vmovups %ymm0, (%rdi)
    addq    $32, %rdi
    decq    %rcx
    jnz     .loop
.tail:
    andq    $7, %rsi
    jz      .done
.tloop:
    vmovss  %xmm0, (%rdi)
    addq    $4, %rdi
    decq    %rsi
    jnz     .tloop
.done:
    vzeroupper
    ret
    .size   generate_data, .-generate_data

    .section .note.GNU-stack,"",@progbits
