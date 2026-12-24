# =============================================================================
# Project:      asm-linux-maintenance
# File:         convert.s
# Description:  Reverse double dabble with the original leading-zero shortcuts.
#               The bisection method follows Hacker's Delight, second edition.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     Bcd2bin
# Input:        rdi = sixteen packed decimal digits, each 0..9.
# Output:       rax = unsigned binary value. Invalid digits are unchecked.
# Clobbers:     SysV caller-saved registers and flags. No external state.
    .global Bcd2bin
    .type   Bcd2bin, @function
Bcd2bin:
    .cfi_startproc
    movq    %rdi, %rax
    cmpq    $9, %rdi
    jbe     .Ldone                      # A single digit already has binary form

    pushq   %rdi                        # Save input and align the call
    .cfi_adjust_cfa_offset 8
    call    nlz_bisect@PLT
    movl    %eax, %ecx                  # Final shift removes unused high bits
    movl    $64, %r8d
    subl    %ecx, %r8d                   # Number of significant packed bits
    movl    %ecx, %r10d
    shrl    $2, %r10d                   # Whole leading nibbles to skip each pass
    popq    %rax
    .cfi_adjust_cfa_offset -8
    xorl    %edx, %edx

.Lextract:
    shrq    $1, %rax                    # Feed zero into the packed half
    rcrq    $1, %rdx                    # Save its low bit in the binary half
    movl    $16, %r9d
    subl    %r10d, %r9d
.Lcorrect:
    # Each shifted digit is 0..4, or 8..12 after receiving a bit from
    # its neighbour. Subtracting three converts the second group to 5..9.
    movl    %eax, %esi
    andl    $15, %esi
    cmpl    $5, %esi
    jb      .Ladvance
    subq    $3, %rax
.Ladvance:
    rorq    $4, %rax
    decl    %r9d
    jnz     .Lcorrect
    # Complete the full rotation without consuming the persistent skip count.
    movl    %r10d, %r9d
    testl   %r9d, %r9d
    jz      .Lnext_bit
.Lrestore:
    rorq    $4, %rax
    decl    %r9d
    jnz     .Lrestore
.Lnext_bit:
    decl    %r8d
    cmpl    $2, %r8d
    jne     .Lextract

    # Only two low bits remain. Neither shift can create a decimal carry.
    .rept   2
    shrq    $1, %rax
    rcrq    $1, %rdx
    .endr
    movq    %rdx, %rax
    shrq    %cl, %rax
.Ldone:
    ret
    .cfi_endproc
    .size   Bcd2bin, .-Bcd2bin

    .section .note.GNU-stack,"",@progbits
