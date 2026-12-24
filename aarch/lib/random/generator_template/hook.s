// =============================================================================
// Project:      asm-linux-maintenance
// File:         hook.s
// Description:  Supply test words to the generator and verify stack alignment.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .bss
    .balign 8
word:
    .skip   8
    .section .text
    .p2align 2
// Store x0 as the next synthetic word. Clobbers x9.
    .global set_word
    .type   set_word, %function
set_word:
    adr     x9, word
    str     x0, [x9]
    ret
    .size   set_word, .-set_word

// Return the synthetic word in x0 or an alignment failure sentinel.
// No arguments. Clobbers x9 and NZCV.
    .global _do_math
    .type   _do_math, %function
_do_math:
    mov     x9, sp
    tst     x9, #15
    b.ne    .Lbad
    adr     x9, word
    ldr     x0, [x9]
    ret
.Lbad:
    ldr     x0, =0xabcdef0123456789
    ret
    .size   _do_math, .-_do_math

    .section .note.GNU-stack,"",%progbits
