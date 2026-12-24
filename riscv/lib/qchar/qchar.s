# =============================================================================
# Project:      asm-linux-maintenance
# File:         qchar.s
# Source:       nasm-archive/examples/qt/qtwidgetnasm/asm/qchar.asm
# Description:  Read one UTF-16 code unit or return the sample letter G.
# Architecture: RISC-V 64 | RV64GC little-endian Linux LP64D
# =============================================================================

    .section .text
    .p2align 2
# getunicode takes a0 pointing to two readable bytes in normal memory.
# Return the raw unsigned code unit in a0, including lone surrogates.
# Use t0 for the upper byte so even odd addresses need no unaligned load.
    .global getunicode
    .type   getunicode, @function
getunicode:
    lbu     t0, 1(a0)
    lbu     a0, 0(a0)
    slli    t0, t0, 8
    or      a0, a0, t0
    ret
    .size   getunicode, .-getunicode

# setunicode takes no argument and returns U+0047 in the low 16 bits.
# Two shifts preserve the upper 48 bits of a0 for the historical assembly
# contract. No memory write. No other register changes.
    .global setunicode
    .type   setunicode, @function
setunicode:
    srli    a0, a0, 16
    slli    a0, a0, 16
    ori     a0, a0, 0x47
    ret
    .size   setunicode, .-setunicode

    .section .note.GNU-stack,"",@progbits
