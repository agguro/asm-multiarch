# =============================================================================
# Project:      asm-linux-maintenance
# File:         palindrome.s
# Author:       Agguro (original palindrome example)
# Description:  Compare mirrored byte pairs and return mismatch in t6.
# Architecture: RISC-V 64 | RV64GC Linux assembly LP64D with private result in t6
# =============================================================================

    .section .text
    .p2align 2
# palindrome_check takes a terminated string in a0. Preserve a0 and a1.
# t6=0 for a palindrome, t6=1 otherwise. Other volatile registers may change.
# Consume t6 immediately after the direct call.
    .global palindrome_check
    .type   palindrome_check, @function
palindrome_check:
    .cfi_startproc
    addi    sp, sp, -32
    sd      ra, 8(sp)
    .cfi_adjust_cfa_offset 32
    .cfi_offset ra, -24
    sd      a0, 16(sp)
    sd      a1, 24(sp)
    call    strlen
    mv      a4, a0
    ld      a0, 16(sp)
    ld      a1, 24(sp)
    ld      ra, 8(sp)
    addi    sp, sp, 32
    .cfi_restore ra
    .cfi_adjust_cfa_offset -32
    mv      a2, a0
    add     a3, a0, a4
    j       .Lpairs
    .cfi_endproc
    .size   palindrome_check, .-palindrome_check

# Palindrome.check takes the string in a1. Inline length scan, same
# t6 result. Save every scratch register the shared loop uses.
    .global Palindrome.check
    .type   Palindrome.check, @function
Palindrome.check:
    .cfi_startproc
    addi    sp, sp, -64
    sd      ra, 8(sp)
    .cfi_adjust_cfa_offset 64
    .cfi_offset ra, -56
    sd      a2, 16(sp)
    sd      a3, 24(sp)
    sd      a4, 32(sp)
    sd      a5, 40(sp)
    sd      a6, 48(sp)
    mv      a2, a1
    mv      a3, a1
.Llength:
    lbu     a5, 0(a3)
    addi    a3, a3, 1
    bnez    a5, .Llength
    addi    a3, a3, -1
    sub     a4, a3, a2
    call    .Lpairs
    ld      a6, 48(sp)
    ld      a4, 32(sp)
    ld      a5, 40(sp)
    ld      a2, 16(sp)
    ld      a3, 24(sp)
    ld      ra, 8(sp)
    addi    sp, sp, 64
    .cfi_restore ra
    .cfi_adjust_cfa_offset -64
    ret
    .cfi_endproc
    .size   Palindrome.check, .-Palindrome.check

# Compare half of a4 bytes between a2 and exclusive end a3. Empty and
# one-byte inputs have no pairs. Clobbers a2–a6 and t6.
    .type   .Lpairs, @function
.Lpairs:
    srli    a4, a4, 1
    beqz    a4, .Lequal
.Lpair:
    lbu     a5, 0(a2)
    addi    a2, a2, 1
    addi    a3, a3, -1
    lbu     a6, 0(a3)
    bne     a5, a6, .Ldifferent
    addi    a4, a4, -1
    bne     a4, zero, .Lpair
.Lequal:
    li      t6, 0
    ret
.Ldifferent:
    li      t6, 1
    ret
    .size   .Lpairs, .-.Lpairs

    .section .note.GNU-stack,"",@progbits
