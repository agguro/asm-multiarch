# =============================================================================
# Project:      asm-linux-maintenance
# File:         u64tobin.s
# Description:  Write 64 bits and a terminator, then select a display suffix.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     u64tobin
# Input:        rdi = value, rsi = 65 writable bytes, rdx = 0 (trim),
#               -1 (auto via LZCNT), or fixed width 1..64.
# Output:       rax = suffix address, rdx = width. Invalid mode returns
#               NULL and zero without stores. Zero has one significant digit.
# Clobbers:     rdi, rcx, r8, r9, rflags. Leaf; no stack or alignment needs.
    .global u64tobin
    .type   u64tobin, @function
u64tobin:
    .cfi_startproc
    cmpq    $-1, %rdx
    jne     .Lvalidate
    lzcntq  %rdi, %rcx                  # Auto only: count significant bits
    movl    $64, %edx
    subq    %rcx, %rdx
    jnz     .Lconvert
    incl    %edx
.Lvalidate:
    cmpq    $64, %rdx
    ja      .Linvalid

.Lconvert:
    movq    %rdi, %rax
    movq    %rsi, %rdi
    movl    $64, %ecx
    xorl    %r9d, %r9d
.Lbit:
    movb    $'0', %r8b
    shlq    $1, %rax
    adcb    $0, %r8b                    # Carry contains the next high bit
    movb    %r8b, (%rdi)
    cmpb    $'1', %r8b
    jne     .Lnext
    testq   %r9, %r9
    jnz     .Lnext
    movq    %rcx, %r9                   # Remaining width at the first one
.Lnext:
    incq    %rdi
    loop    .Lbit
    movb    $0, (%rdi)

    testq   %rdx, %rdx
    jnz     .Lsuffix
    movl    $1, %edx                    # Trim mode without LZCNT
    testq   %r9, %r9
    cmovnzq %r9, %rdx
.Lsuffix:
    movq    %rdi, %rax
    subq    %rdx, %rax
    ret

.Linvalid:
    xorl    %eax, %eax
    xorl    %edx, %edx
    ret
    .cfi_endproc
    .size   u64tobin, .-u64tobin

    .section .note.GNU-stack,"",@progbits
