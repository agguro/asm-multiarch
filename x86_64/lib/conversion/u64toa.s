# =============================================================================
# Project:      asm-linux-maintenance
# File:         u64toa.s
# Description:  Format an unsigned quadword backwards using reciprocal division.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     u64toa
# Input:        rdi = value, rsi = writable buffer, rdx = byte capacity.
# Output:       rax = 0, rsi = digits, rdx = length; no NUL. On overflow
#               rax = 1; low digits may have been stored. Preserves rdi.
# Clobbers:     rcx, r8-r11, rflags. Leaf, no stack or alignment requirement.
    .global u64toa
    .type   u64toa, @function
u64toa:
    .cfi_startproc
    leaq    (%rsi,%rdx), %r9
    movq    %r9, %rcx
    movq    %rdi, %rax
    movabsq $0xcccccccccccccccd, %r8    # Ceiling of 2^67 / 10

.Ldigit:
    cmpq    %rsi, %rcx                  # Check before decrement, even for zero
    je      .Lshort
    decq    %rcx
    movq    %rax, %r11
    mulq    %r8
    shrq    $3, %rdx                    # High half >> 3 gives floor(n / 10)
    leaq    (%rdx,%rdx,4), %r10
    addq    %r10, %r10
    subq    %r10, %r11                  # Remainder = n - 10 * quotient
    addb    $'0', %r11b
    movb    %r11b, (%rcx)
    movq    %rdx, %rax
    testq   %rax, %rax
    jnz     .Ldigit

    movq    %r9, %rdx
    subq    %rcx, %rdx
    movq    %rcx, %rsi
    ret                                 # Final quotient is already zero

.Lshort:
    movl    $1, %eax
    ret
    .cfi_endproc
    .size   u64toa, .-u64toa

    .section .note.GNU-stack,"",@progbits
