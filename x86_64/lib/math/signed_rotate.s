# =============================================================================
# Project:      asm-linux-maintenance
# File:         signed_rotate.s
# Description:  Rotate a bit window while preserving its sign and outside bits.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     srol
# Input:        rdi = value, rsi = signed field width, rdx = unsigned count.
# Output:       rax = low width-1 bits rotated left. Width outside 2..64
#               returns the entire input unchanged, as does zero count.
# Clobbers:     rcx, rdx, r8-r10, flags. Leaf without memory access.
    .global srol
    .type   srol, @function
srol:
    .cfi_startproc
    xorl    %r10d, %r10d
    jmp     .Lrotate
    .cfi_endproc
    .size   srol, .-srol

# Function:     sror
# Input:        rdi = value, rsi = signed field width, rdx = unsigned count.
# Output:       rax = low width-1 bits rotated right, otherwise as for srol.
# Clobbers:     rcx, rdx, r8-r10, flags. Leaf without memory access.
    .global sror
    .type   sror, @function
sror:
    .cfi_startproc
    movl    $1, %r10d
    jmp     .Lrotate
    .cfi_endproc
    .size   sror, .-sror

# Function:     rotate_body (private tail target)
# Input:        As for srol; r10d = 0 for left, 1 for right.
# Output:       rax = rotated value, unselected bits unchanged.
# Clobbers:     rcx, rdx, r8-r10, flags. Shares the caller's return address.
    .type   rotate_body, @function
rotate_body:
.Lrotate:
    .cfi_startproc
    movq    %rdi, %rax
    leaq    -2(%rsi), %rcx
    cmpq    $62, %rcx                   # Unsigned check catches 0 and 1 too
    ja      .Ldone
    leaq    -1(%rsi), %r8               # Body width excludes the sign bit
    movq    %rdx, %rax
    xorl    %edx, %edx
    divq    %r8
    movq    %rdi, %rax
    testq   %rdx, %rdx
    jz      .Ldone

    movl    %r8d, %ecx
    movq    $-1, %r9
    shlq    %cl, %r9                    # Sign bit and all higher bits
    andq    %r9, %rax
    notq    %r9
    movq    %rdi, %rcx
    andq    %r9, %rcx
    # A right rotation by n equals a left rotation by width - n.
    subq    %rdx, %r8
    testl   %r10d, %r10d
    jz      .Lleft
    xchgq   %r8, %rdx
.Lleft:
    movq    %rcx, %r10
    movb    %dl, %cl
    shlq    %cl, %r10
    andq    %r9, %r10
    orq     %r10, %rax
    andq    %rdi, %r9
    movb    %r8b, %cl
    shrq    %cl, %r9
    orq     %r9, %rax
.Ldone:
    ret
    .cfi_endproc
    .size   rotate_body, .-rotate_body

    .section .note.GNU-stack,"",@progbits
