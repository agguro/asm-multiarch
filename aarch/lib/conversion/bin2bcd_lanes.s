// =============================================================================
// Project:      asm-linux-maintenance
// File:         bin2bcd_lanes.s
// Author:       Aguas Guerreiro Roberto (agguro), original table variants
// Description:  Return the units digit of each independent unsigned halfword.
// Architecture: AArch64 | Armv8-A Linux AAPCS64 with ASIMD
// =============================================================================

    .section .rodata
    .balign 16
.Lconstants:
    .fill   8, 2, 0xcccd
    .fill   8, 2, 10

    .section .text
    .p2align 2
// Widen both halves before scaling. The quotient fits in sixteen
// bits, so retain bits 16–31 and shift those down another three.
    .macro  units src
    umull   v4.4s, \src\().4h, v2.4h
    umull2  v5.4s, \src\().8h, v2.8h
    shrn    v4.4h, v4.4s, #16
    shrn2   v4.8h, v5.4s, #16
    ushr    v4.8h, v4.8h, #3
    mls     \src\().8h, v4.8h, v3.8h
    .endm

// Callers check HWCAP_ASIMD. Eight lanes enter and leave in x1:x0.
// Sixteen lanes enter in v0 then v1 and fill 32 bytes at x0.
// Clobbers x2 and v0–v5. Table variants read aligned constants.
    .macro  lanes name, wide, table
    .global \name
    .type   \name, %function
\name:
    .if     \table
    adrp    x2, .Lconstants
    add     x2, x2, :lo12:.Lconstants
    ldp     q2, q3, [x2]
    .else
    mov     w2, #0xcccd
    dup     v2.8h, w2
    movi    v3.8h, #10
    .endif
    .if     \wide
    units   v0
    units   v1
    stp     q0, q1, [x0]
    .else
    fmov    d0, x0
    ins     v0.d[1], x1
    units   v0
    fmov    x0, d0
    umov    x1, v0.d[1]
    .endif
    ret
    .size   \name, .-\name
    .endm
    lanes   bin2bcd_uint128, 0, 0
    lanes   bin2bcd_uint128_table, 0, 1
    lanes   bin2bcd_uint256, 1, 0
    lanes   bin2bcd_uint256_table, 1, 1

    .section .note.GNU-stack,"",%progbits
