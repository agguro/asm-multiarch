# =============================================================================
# Project:      asm-linux-maintenance
# File:         hook.s
# Description:  Supply test words to the generator template and check alignment.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .bss
    .balign 8
word:
    .skip   8

    .section .text

# Function:     set_word
# Input:        rdi = next test value.
# Output:       Update the synthetic result.
# Clobbers:     None.
    .global set_word
    .type   set_word, @function
set_word:
    movq    %rdi, word(%rip)
    ret
    .size   set_word, .-set_word

# Function:     _do_math
# Input:        None.
# Output:       rax = test value or a sentinel on misaligned calls.
# Clobbers:     flags.
    .global _do_math
    .type   _do_math, @function
_do_math:
    leaq    8(%rsp), %rax
    testq   $15, %rax
    jnz     .Lbad
    movq    word(%rip), %rax
    ret
.Lbad:
    movabsq $0xabcdef0123456789, %rax
    ret
    .size   _do_math, .-_do_math

    .section .note.GNU-stack,"",@progbits
