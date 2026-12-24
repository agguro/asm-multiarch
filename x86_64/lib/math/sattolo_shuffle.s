# =============================================================================
# Project:      asm-linux-maintenance
# File:         sattolo_shuffle.s
# Description:  Produce one cycle by swapping only with earlier positions.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     sattolo_shuffle
# Input:        rdi = writable byte array, rsi = length. Requires user RDTSC.
# Output:       In-place permutation. Length below two leaves memory alone.
# Clobbers:     rax, rcx, rdx, r8, r9, flags. No stack or alignment needs.
    .global sattolo_shuffle
    .type   sattolo_shuffle, @function
sattolo_shuffle:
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
    movq    %r8, %r9                    # j < i forces one cycle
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
    .size   sattolo_shuffle, .-sattolo_shuffle

    .section .note.GNU-stack,"",@progbits
