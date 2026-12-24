# =============================================================================
# Project:      asm-linux-maintenance
# File:         hook.s
# Description:  Supply test words to the generator and verify stack alignment.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .bss
    .balign 8
word:
    .skip   8
    .section .text
    .p2align 2
# Store a0 as the next synthetic word. Clobbers t0.
    .global set_word
    .type   set_word, @function
set_word:
    lla     t0, word
    sd      a0, 0(t0)
    ret
    .size   set_word, .-set_word

# Return the synthetic word in a0 or an alignment failure sentinel.
# No arguments. Clobbers t0 and t5.
    .global _do_math
    .type   _do_math, @function
_do_math:
    mv      t0, sp
    andi    t5, t0, 15
    bne     t5, zero, .Lbad
    lla     t0, word
    ld      a0, 0(t0)
    ret
.Lbad:
    li      a0, 0xabcdef0123456789
    ret
    .size   _do_math, .-_do_math

    .section .note.GNU-stack,"",@progbits
