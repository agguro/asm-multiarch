# =============================================================================
# Project:      asm-linux-maintenance
# File:         mt_decimal.inc
# Description:  The two backwards decimal loops in the Mersenne Twister demos.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

# Function:     ConvertToDecimal
# Input:        rax = unsigned integer, digits_end = end of scratch space.
# Output:       rsi = first digit, rdx = byte length, DF clear.
# Clobbers:     rax, rcx, rdi, flags.
    .type   ConvertToDecimal, @function
ConvertToDecimal:
    leaq    digits_end-1(%rip), %rdi
    movl    $10, %ecx
    .ifdef  manual
    testq   %rax, %rax
    jnz     .Lmanual
    movb    $'0', (%rdi)
    decq    %rdi
    jmp     .Lspan
.Lmanual:
    xorl    %edx, %edx
    divq    %rcx
    addb    $'0', %dl
    movb    %dl, (%rdi)
    decq    %rdi
    testq   %rax, %rax
    jnz     .Lmanual
    .else
    std
.Lbackwards:
    xorl    %edx, %edx
    divq    %rcx
    xchgq   %rax, %rdx
    orb     $'0', %al
    stosb
    xchgq   %rax, %rdx
    testq   %rax, %rax
    jnz     .Lbackwards
    cld
    .endif
.Lspan:
    leaq    1(%rdi), %rsi
    leaq    digits_end(%rip), %rdx
    subq    %rsi, %rdx
    ret
    .size   ConvertToDecimal, .-ConvertToDecimal

    .section .note.GNU-stack,"",@progbits
