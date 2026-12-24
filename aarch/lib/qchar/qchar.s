// =============================================================================
// Project:      asm-linux-maintenance
// File:         qchar.s
// Source:       nasm-archive/examples/qt/qtwidgetnasm/asm/qchar.asm
// Description:  Read one UTF-16 code unit or return the sample letter G.
// Architecture: AArch64 | Armv8-A little-endian Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2
// getunicode takes x0 pointing to two readable bytes in normal memory.
// Return the raw unsigned code unit in x0, including lone surrogates.
// Only x0 changes. Linux permits unaligned halfwords in normal memory.
    .global getunicode
    .type   getunicode, %function
getunicode:
    ldrh    w0, [x0]
    ret
    .size   getunicode, .-getunicode

// setunicode takes no argument and returns U+0047 in the low 16 bits.
// MOVK preserves the upper 48 bits of x0 for the historical assembly
// contract. No memory write. No other register or flag changes.
    .global setunicode
    .type   setunicode, %function
setunicode:
    movk    x0, #0x47
    ret
    .size   setunicode, .-setunicode

    .section .note.GNU-stack,"",%progbits
