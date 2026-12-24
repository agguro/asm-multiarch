# =============================================================================
# Project:      asm-linux-maintenance
# File:         fisher_yates_shuffle.s
# Description:  Demonstrate descending Fisher-Yates with timestamp samples.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     fisher_yates_shuffle
# Input:        rdi = writable byte array, rsi = length. Requires user RDTSC.
# Output:       In-place permutation. Length below two leaves memory alone.
# Clobbers:     rax, rcx, rdx, r8, r9, flags. No stack or alignment needs.
    .global fisher_yates_shuffle
    .type   fisher_yates_shuffle, @function
fisher_yates_shuffle:
    .cfi_startproc
    cmpq    $2, %rsi
    jb      .Ldone
    leaq    -1(%rsi), %r8
.Lstep:
    # Preserve the low timestamp sample and empirical shift. This is
    # a demonstration, not a source of independent or uniform choices.
    .ifdef  TEST_TICK
    movl    $TEST_TICK, %eax
    .else
    rdtsc
    .endif
    shrl    $3, %eax
    xorl    %edx, %edx
    leaq    1(%r8), %r9                 # j <= i permits self-swaps
    divq    %r9
    movb    (%rdi,%r8), %al
    movb    (%rdi,%rdx), %cl
    movb    %cl, (%rdi,%r8)
    movb    %al, (%rdi,%rdx)
    decq    %r8
    jnz     .Lstep
.Ldone:
    ret
    .cfi_endproc
    .size   fisher_yates_shuffle, .-fisher_yates_shuffle

    .section .note.GNU-stack,"",@progbits
