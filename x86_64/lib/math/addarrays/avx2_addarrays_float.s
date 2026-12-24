# =============================================================================
# Project:      asm-linux-maintenance
# File:         avx2_addarrays_float.s
# Description:  Sum eight floats per iteration and handle trailing floats.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     avx2_addarrays_float
# Input:        rdi = destination, rsi and rdx = inputs, rcx = count.
# Output:       Store count binary32 sums with AVX, exact aliasing allowed.
# Clobbers:     rdi, rsi, rdx, rcx, r8, ymm0-1, upper vector halves and flags.
    .global avx2_addarrays_float
    .type   avx2_addarrays_float, @function
    .balign 32
avx2_addarrays_float:
    pushq   %rbp
    movq    %rsp, %rbp
    movq    %rcx, %r8
    shrq    $3, %rcx                    # Divide count by 8 (YMM holds 8 floats)
    jz      .tail                       # If less than 8, go straight to scalar tail
.loop:
    vmovups (%rsi), %ymm0               # Load 8 floats from src1
    vaddps  (%rdx), %ymm0, %ymm1        # Floating point add 8 floats
    vmovups %ymm1, (%rdi)               # Store 8 results to dest
    addq    $32, %rsi                   # Move pointers (8 * 4 bytes = 32)
    addq    $32, %rdx
    addq    $32, %rdi
    decq    %rcx
    jnz     .loop
.tail:
    andq    $7, %r8                     # Get remainder (count % 8)
    jz      .done
.tloop:
    vmovss  (%rsi), %xmm0               # Scalar load
    vaddss  (%rdx), %xmm0, %xmm0
    vmovss  %xmm0, (%rdi)
    addq    $4, %rsi
    addq    $4, %rdx
    addq    $4, %rdi
    decq    %r8
    jnz     .tloop
.done:
    vzeroupper
    leave
    ret
    .size   avx2_addarrays_float, .-avx2_addarrays_float

    .section .note.GNU-stack,"",@progbits
