# =============================================================================
# Project:      asm-linux-maintenance
# File:         qchar.s
# Source:       nasm-archive/examples/qt/qtwidgetnasm/asm/qchar.asm
# Description:  Read one UTF-16 code unit or return the sample letter G.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     getunicode
# Input:        rdi = pointer to two readable little-endian bytes.
# Output:       rax = zero-extended code unit, including isolated surrogates.
# Clobbers:     rax and arithmetic flags.
    .global getunicode
    .type   getunicode, @function
getunicode:
    xorl    %eax, %eax
    movw    (%rdi), %ax
    ret
    .size   getunicode, .-getunicode

# Function:     setunicode
# Input:        None. The historical name does not imply a memory store.
# Output:       ax = U+0047. The upper 48 bits of rax remain unchanged.
# Clobbers:     ax only.
    .global setunicode
    .type   setunicode, @function
setunicode:
    movw    $0x0047, %ax
    ret
    .size   setunicode, .-setunicode

    .section .note.GNU-stack,"",@progbits
