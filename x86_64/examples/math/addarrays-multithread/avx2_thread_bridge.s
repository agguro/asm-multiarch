# =============================================================================
# Project:      asm-linux-maintenance
# File:         avx2_thread_bridge.s
# Description:  Unpack a pthread argument block for the addition worker.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     avx2_thread_bridge
# Input:        rdi = pointer to four qwords (dest, left, right, count).
# Output:       rax = NULL after storing all sums.
# Clobbers:     SysV volatile registers and flags.
    .global avx2_thread_bridge
    .type   avx2_thread_bridge, @function
    .balign 32
avx2_thread_bridge:
    pushq   %rbp
    movq    %rsp, %rbp
    movq    0(%rdi),  %r8               # temp dest
    movq    8(%rdi),  %rsi              # src1
    movq    16(%rdi), %rdx              # src2
    movq    24(%rdi), %rcx              # count
    movq    %r8, %rdi                   # Worker expects dest in rdi
    call    avx2_addarrays_float
    xorq    %rax, %rax
    leave
    ret
    .size   avx2_thread_bridge, .-avx2_thread_bridge

    .section .note.GNU-stack,"",@progbits
