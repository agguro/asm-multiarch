# =============================================================================
# Project:      asm-linux-maintenance
# File:         sort.s
# Author:       Agguro (original demonstration, 2012)
# Description:
#   Compare the three archived pass bounds with the same signed comparison,
#   overlapping LODSQ pair and register XOR swap. Select STEP at assembly time.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text
    .equ    ELEMENT_BYTES, 8
    .if     STEP < 0 || STEP > 2
    .error  "STEP must be 0, 1 or 2"
    .endif

# Function:     bubble_sort
#   Sort in place, stably. No allocation, no errors or hidden state.
# Input:        rdi = writable int64 array, rsi = element count (zero permits NULL)
# Output:       rax = comparisons, rdx = swaps, both modulo 2^64
# Clobbers:     rax, rcx, rdx, rsi, r8-r11, arithmetic flags; DF clear per SysV
#   A valid contiguous array is required; unaligned elements are supported.
    .global bubble_sort
    .type   bubble_sort, @function
bubble_sort:
    .cfi_startproc
    xorl    %r8d, %r8d
    xorl    %r9d, %r9d
    cmpq    $2, %rsi
    jb      .Lcounts
    leaq    -1(%rsi), %r10          # Last legal right index, not element count

.Lpass:
    xorl    %r11d, %r11d            # Swap flag (0/1) or last swapped right index
    movl    $1, %ecx
    movq    %rdi, %rsi

.Lpair:
    lodsq
    movq    %rax, %rdx
    lodsq
    incq    %r8
    cmpq    %rdx, %rax
    jge     .Ladvance               # Equal keys stay in their original order

    # Keep the archive's three-XOR exchange, not a memory XCHG (implicit lock).
    xorq    %rdx, %rax
    xorq    %rax, %rdx
    xorq    %rdx, %rax
    movq    %rdx, -2*ELEMENT_BYTES(%rsi)
    movq    %rax, -ELEMENT_BYTES(%rsi)
    incq    %r9
    .if     STEP == 2
    movq    %rcx, %r11
    .else
    movl    $1, %r11d
    .endif

.Ladvance:
    subq    $ELEMENT_BYTES, %rsi    # Reuse the right element as the next left
    incq    %rcx
    cmpq    %r10, %rcx
    jbe     .Lpair

    testq   %r11, %r11
    jz      .Lcounts
    .if     STEP == 0
    jmp     .Lpass                  # Full passes until one makes no swaps
    .else
    .if     STEP == 2
    movq    %r11, %r10              # Suffix from the last swap is already final
    .endif
    decq    %r10                    # Step 1 removes exactly one maximum per pass
    jnz     .Lpass
    .endif

.Lcounts:
    movq    %r8, %rax
    movq    %r9, %rdx
    ret
    .cfi_endproc
    .size   bubble_sort, .-bubble_sort

    .section .note.GNU-stack, "", @progbits
