# =============================================================================
# Project:      asm-linux-maintenance
# File:         decimal.s
# Description:  Agguro's variable-width division by ten for timed math examples.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     Bits128ToDecimal
# Input:        rdx:rax = unsigned value, rdi = end of 39-byte workspace.
# Output:       rsi = first digit, rdx = byte count. No terminator.
# Clobbers:     rax, rcx, r8, flags.
    .global Bits128ToDecimal
    .hidden Bits128ToDecimal
    .type   Bits128ToDecimal, @function
Bits128ToDecimal:
    subq    $32, %rsp                   # Four zero-extended base-2^32 limbs
    movl    %eax, %ecx
    movq    %rcx, (%rsp)
    shrq    $32, %rax
    movq    %rax, 8(%rsp)
    movl    %edx, %ecx
    movq    %rcx, 16(%rsp)
    shrq    $32, %rdx
    movq    %rdx, 24(%rsp)
    movq    %rdi, %rsi
    movl    $10, %r8d
.Ldigit:
    movl    $3, %ecx
.Lskip:
    cmpq    $0, (%rsp,%rcx,8)
    jne     .Ldivide
    decl    %ecx
    jns     .Lskip
    cmpq    %rdi, %rsi
    jne     .Ldone
    decq    %rsi
    movb    $'0', (%rsi)                # Input itself was zero
    jmp     .Ldone
.Ldivide:
    xorl    %edx, %edx
.Llimb:
    shlq    $32, %rdx                   # Bring down the next limb
    movq    (%rsp,%rcx,8), %rax
    orq     %rdx, %rax
    xorl    %edx, %edx
    idivq   %r8                         # Dividend < 10 * 2^32
    movq    %rax, (%rsp,%rcx,8)
    decl    %ecx
    jns     .Llimb
    addb    $'0', %dl
    decq    %rsi
    movb    %dl, (%rsi)
    jmp     .Ldigit
.Ldone:
    movq    %rdi, %rdx
    subq    %rsi, %rdx
    addq    $32, %rsp
    ret
    .size   Bits128ToDecimal, .-Bits128ToDecimal

    .section .note.GNU-stack,"",@progbits
