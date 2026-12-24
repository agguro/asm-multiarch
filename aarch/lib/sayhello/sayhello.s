// =============================================================================
// Project:      asm-linux-maintenance
// File:         sayhello.s
// Source:       nasm-archive/examples/qt/qtwidgetnasm/asm/sayhello.asm
// Description:  Return the original UTF-16 greeting for a Qt widget caller.
// Architecture: AArch64 | Armv8-A little-endian Linux AAPCS64
// =============================================================================

    .section .rodata
    .balign 2
.Lhello:
    // Each ASCII character occupies a little-endian 16-bit code unit.
    .short  'H', 'e', 'l', 'l', 'o', ' ', 'f', 'r', 'o', 'm', ' '
    .short  'N', 'a', 's', 'm', '.'
    .short  0                           // QString reads through this terminator
    .byte   0                           // Preserve the final archive padding byte

    .section .text

    .p2align 2
// No input. Return a borrowed UTF-16LE string in x0, valid while this
// module remains loaded. Only x0 changes. Do not write or free the bytes.
    .global sayhello
    .type   sayhello, %function
sayhello:
    adrp    x0, .Lhello
    add     x0, x0, :lo12:.Lhello
    ret
    .size   sayhello, .-sayhello

    .section .note.GNU-stack,"",%progbits
