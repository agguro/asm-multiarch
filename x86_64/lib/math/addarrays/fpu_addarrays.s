# =============================================================================
# Project:      asm-linux-maintenance
# File:         fpu_addarrays.s
# Description:  Add binary32 elements using one free x87 stack slot.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     fpu_addarrays
# Input:        rdi = destination, rsi and rdx = sources, rcx = size_t count.
#               Add binary32 elements using one free x87 stack slot. Requires x87.
# Output:       Store sums in order. Exact aliasing is supported.
# Clobbers:     rdi, rsi, rdx, rcx, x87 status and flags.
    .global fpu_addarrays
    .type   fpu_addarrays, @function
    .balign 32
fpu_addarrays:
    testq   %rcx, %rcx
    jz      .Ldone
.Lloop:
    flds    (%rsi)
    fadds   (%rdx)
    fstps   (%rdi)
    addq    $4, %rsi
    addq    $4, %rdx
    addq    $4, %rdi
    decq    %rcx
    jnz     .Lloop
.Ldone:
    ret
    .size   fpu_addarrays, .-fpu_addarrays

    .section .note.GNU-stack,"",@progbits
