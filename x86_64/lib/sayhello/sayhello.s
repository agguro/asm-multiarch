# =============================================================================
# Project:      asm-linux-maintenance
# File:         sayhello.s
# Source:       nasm-archive/examples/qt/qtwidgetnasm/asm/sayhello.asm
# Description:  Return the original UTF-16 greeting for a Qt widget caller.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .rodata
    .balign 2
.Lhello:
    # Each ASCII character occupies a little-endian 16-bit code unit.
    .short  'H', 'e', 'l', 'l', 'o', ' ', 'f', 'r', 'o', 'm', ' '
    .short  'N', 'a', 's', 'm', '.'
    .short  0                           # QString reads through this terminator
    .byte   0                           # Preserve the final archive padding byte

    .section .text

# Function:     sayhello
# Input:        None.
# Output:       rax = borrowed pointer to a NUL-terminated UTF-16LE string.
# Clobbers:     rax only. The caller must not free or modify the storage.
    .global sayhello
    .type   sayhello, @function
sayhello:
    leaq    .Lhello(%rip), %rax
    ret
    .size   sayhello, .-sayhello

    .section .note.GNU-stack,"",@progbits
