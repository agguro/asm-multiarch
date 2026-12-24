// =============================================================================
// Project:      asm-linux-maintenance
// File:         bin2hex_vectors.s
// Author:       Aguas Guerreiro Roberto (agguro), original table versions
// Description:  Convert SIMD bytes to planar or interleaved uppercase hex.
// Architecture: AArch64 | Armv8-A Linux AAPCS64 with ASIMD
// =============================================================================

    .section .rodata
    .balign 16
.Lconstants:
    .fill   16, 1, 15
    .fill   16, 1, 48
    .fill   16, 1, 57
    .fill   16, 1, 7

    .section .text
    .p2align 2
// Check HWCAP_ASIMD. Pass 16 bytes in v0 or 32 in v0 followed by
// v1 and twice as many writable bytes at x0. No terminator. Clobbers
// x2, v2–v7 and v16. Unaligned normal memory is supported.
    .macro  half src, offset, stride
    ushr    v2.16b, \src\().16b, #4
    and     v3.16b, \src\().16b, v4.16b
    .irp    digit, v2.16b, v3.16b
    add     \digit, \digit, v5.16b
    cmhi    v16.16b, \digit, v6.16b
    and     v16.16b, v16.16b, v7.16b
    add     \digit, \digit, v16.16b
    .endr
    .if     \stride
    str     q2, [x0, #\offset]
    str     q3, [x0, #(\offset+\stride)]
    .else
    // A structured store alternates high and low digits in lane order.
    add     x2, x0, #\offset
    st2     {v2.16b, v3.16b}, [x2]
    .endif
    .endm
    .macro  vector name, count, table, planar
    .global \name
    .type   \name, %function
\name:
    .if     \table
    adrp    x2, .Lconstants
    add     x2, x2, :lo12:.Lconstants
    ldp     q4, q5, [x2]
    ldp     q6, q7, [x2, #32]
    .else
    movi    v4.16b, #15
    movi    v5.16b, #48
    movi    v6.16b, #57
    movi    v7.16b, #7
    .endif
    half    v0, 0, (\count*\planar)
    .if     \count == 32
    half    v1, (32-16*\planar), (\count*\planar)
    .endif
    ret
    .size   \name, .-\name
    .endm
    vector  bin2hexascii_uint128, 16, 0, 1
    vector  bin2hexascii_uint256, 32, 0, 1
    vector  bin2hexascii_uint128_table, 16, 1, 1
    vector  bin2hexascii_uint256_table, 32, 1, 1
    vector  bin2hex_uint128, 16, 0, 0
    vector  bin2hex_uint256, 32, 0, 0

    .section .note.GNU-stack,"",%progbits
