# =============================================================================
# Project:      asm-linux-maintenance
# File:         merge_shuffle.s
# Description:  Recursively shuffle halves then exchange bytes with the midpoint.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     merge_shuffle
# Input:        rdi = writable byte array, rsi = length. Requires user RDTSC.
# Output:       In-place permutation, no access for lengths 0 or 1.
# Clobbers:     rax, rcx, rdx, rdi, rsi, flags. O(log n) stack depth.
    .global merge_shuffle
    .type   merge_shuffle, @function
merge_shuffle:
    .cfi_startproc
.Lrecurse:
    cmpq    $2, %rsi
    jb      .Ldone
    # Three saved registers retain the range across both calls and
    # leave rsp aligned to sixteen for each recursive descent.
    pushq   %r12
    .cfi_adjust_cfa_offset 8
    .cfi_offset %r12, -16
    pushq   %r13
    .cfi_adjust_cfa_offset 8
    .cfi_offset %r13, -24
    pushq   %r14
    .cfi_adjust_cfa_offset 8
    .cfi_offset %r14, -32
    movq    %rdi, %r12
    movq    %rsi, %r13
    shrq    $1, %rsi
    movq    %rsi, %r14
    call    .Lrecurse
    leaq    (%r12,%r14), %rdi
    movq    %r13, %rsi
    subq    %r14, %rsi                  # Right half gets an odd extra byte
    call    .Lrecurse

    movq    %r13, %rcx
.Lmerge:
    decq    %rcx
    .ifdef  TEST_TICK
    movl    $TEST_TICK, %eax
    .else
    rdtsc
    .endif
    testb   $1, %al                     # Timing-dependent, not a uniform merge
    jz      .Lnext
    movb    (%r12,%rcx), %al
    movb    (%r12,%r14), %dl
    movb    %dl, (%r12,%rcx)
    movb    %al, (%r12,%r14)
.Lnext:
    testq   %rcx, %rcx
    jnz     .Lmerge
    popq    %r14
    .cfi_restore %r14
    .cfi_adjust_cfa_offset -8
    popq    %r13
    .cfi_restore %r13
    .cfi_adjust_cfa_offset -8
    popq    %r12
    .cfi_restore %r12
    .cfi_adjust_cfa_offset -8
.Ldone:
    ret
    .cfi_endproc
    .size   merge_shuffle, .-merge_shuffle

    .section .note.GNU-stack,"",@progbits
