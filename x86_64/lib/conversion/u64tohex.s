# =============================================================================
# Project:      asm-linux-maintenance
# File:         u64tohex.s
# Description:  Emit right-aligned uppercase hexadecimal digits with a 0x prefix.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     u64tohex
# Input:        rdi = value, rsi = writable buffer, rdx = byte capacity.
# Output:       rax = 0, rsi = prefix, rdx = length including prefix, no NUL.
#               On overflow rax = 1; low digits may remain. Preserves rdi.
# Clobbers:     rcx, r8, r9, rflags. Leaf; unaligned buffers allowed.
    .global u64tohex
    .type   u64tohex, @function
u64tohex:
    .cfi_startproc
    leaq    (%rsi,%rdx), %r9
    movq    %r9, %rcx
    movq    %rdi, %rax

.Ldigit:
    cmpq    %rsi, %rcx
    je      .Lshort
    decq    %rcx
    movl    %eax, %r8d
    andl    $15, %r8d
    cmpb    $10, %r8b
    jb      .Lnumeric
    addb    $('A'-'0'-10), %r8b         # Translate nibbles 10..15 to A..F
.Lnumeric:
    addb    $'0', %r8b
    movb    %r8b, (%rcx)
    shrq    $4, %rax
    jnz     .Ldigit

    movq    %rcx, %rdx
    subq    %rsi, %rdx                  # Require room for both prefix bytes
    cmpq    $2, %rdx
    jb      .Lshort
    leaq    -2(%rcx), %rsi
    movw    $0x7830, (%rsi)             # Little-endian "0x"
    movq    %r9, %rdx
    subq    %rsi, %rdx
    ret                                 # Last shift left rax zero

.Lshort:
    movl    $1, %eax
    ret
    .cfi_endproc
    .size   u64tohex, .-u64tohex

    .section .note.GNU-stack,"",@progbits
