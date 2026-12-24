# =============================================================================
# Project:      asm-linux-maintenance
# File:         josephus.s
# Description:  Rotate the leading one within the significant bits.
# Source:       Numberphile, https://www.youtube.com/watch?v=uCsD3ZGzMgE
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2

# Unsigned circle size a0. Remove every second position. Return the
# one-based survivor in a0 or zero for an empty circle. Uses volatile
# registers and a 16-byte frame across nlz_bisect. No error return.
    .global rotateLeft
    .type   rotateLeft, @function
rotateLeft:
    .cfi_startproc
    beqz    a0, .Ldone
    addi    sp, sp, -16
    .cfi_def_cfa_offset 16
    sd      ra, 8(sp)
    .cfi_offset ra, -8
    sd      a0, 0(sp)
    call    nlz_bisect
    ld      t0, 0(sp)
    ld      ra, 8(sp)
    .cfi_restore ra
    addi    sp, sp, 16
    .cfi_def_cfa_offset 0
    sll     t0, t0, a0              # Normalize first one to bit 63.
    srli    t1, t0, 63              # Preserve the explicit carry bit.
    slli    t0, t0, 1
    srl     t0, t0, a0              # Restore scale after shifting once.
    or      a0, t0, t1
.Ldone:
    ret
    .cfi_endproc
    .size   rotateLeft, .-rotateLeft

    .section .note.GNU-stack,"",@progbits
