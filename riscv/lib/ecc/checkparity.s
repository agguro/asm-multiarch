# =============================================================================
# Project:      asm-linux-maintenance
# File:         checkparity.s
# Description:  Verify parity at either end of a payload without an x86 PF.
# Source:       checkparitybit.asm updated 17/04/2021 and basics/checkparity.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2
# Compute population modulo two in the low bit of a zero-extended byte.
    .macro  byte_fold reg
    srli    t0, \reg, 4
    xor     \reg, \reg, t0
    srli    t0, \reg, 2
    xor     \reg, \reg, t0
    srli    t0, \reg, 1
    xor     \reg, \reg, t0
    andi    \reg, \reg, 1
    .endm

# checkparitybit / checkparity take the low byte of a0 with parity at
# bit zero and a1 = 0 even or 1 odd. Return a0 = 1 for a match, 0 otherwise.
# Clobber a2, a3 and t0. Two flipped bits can still give a match.
    .global checkparitybit, checkparity
    .type   checkparitybit, @function
    .type   checkparity, @function
checkparitybit:
checkparity:
    andi    a0, a0, 255
    srli    a2, a0, 1
    mv      a3, a2
    byte_fold a3
    xor     a3, a3, a1
    slli    t0, a2, 1
    or      a3, a3, t0              # Reconstruct the transmitted byte
    xor     a0, a3, a0
    seqz    a0, a0
    ret
    .size   checkparitybit, .-checkparitybit
    .size   checkparity, .-checkparity

# checkparity63 takes a0 with parity in bit 63 and a1 = 0 even or 1 odd.
# Return match in a0 as above and predicted bit in a1 for assembly callers.
# Clobber a2, a3, a4 and t0. Every odd byte toggles the prediction.
    .global checkparity63
    .type   checkparity63, @function
checkparity63:
    srli    a2, a0, 63
    slli    a0, a0, 1
    srli    a0, a0, 1
    li      a3, 8
.Lbyte:
    andi    a4, a0, 255
    byte_fold a4
    xor     a1, a1, a4
    srli    a0, a0, 8
    addi    a3, a3, -1
    bne     a3, zero, .Lbyte
    xor     a0, a1, a2
    seqz    a0, a0
    ret
    .size   checkparity63, .-checkparity63

    .section .note.GNU-stack,"",@progbits
