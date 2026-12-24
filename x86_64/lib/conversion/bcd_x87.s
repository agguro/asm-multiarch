# =============================================================================
# Project:      asm-linux-maintenance
# File:         bcd_x87.s
# Description:  Convert between signed binary integers and x87 packed decimal.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     fpubcdtohex
# Input:        rdi = ten readable x87 BCD bytes, rsi = eight writable bytes.
# Output:       Store a signed quadword. Both signs of decimal zero yield zero.
# Clobbers:     x87 status; uses one free x87 slot and restores stack depth.
#               Only valid packed decimal inputs are supported. No alignment.
    .global fpubcdtohex
    .type   fpubcdtohex, @function
fpubcdtohex:
    .cfi_startproc
    fbld    (%rdi)                      # Nine digit pairs then the sign byte
    fistpq  (%rsi)                      # All 18-digit magnitudes fit int64
    ret
    .cfi_endproc
    .size   fpubcdtohex, .-fpubcdtohex

# Function:     fpuhextobcd
# Input:        rdi = readable signed quadword, absolute value below 10^18;
#               rsi = ten writable bytes. No alignment requirement.
# Output:       Store nine packed digit pairs and sign byte 00 or 80 hex.
# Clobbers:     x87 status; uses one free x87 slot and restores stack depth.
    .global fpuhextobcd
    .type   fpuhextobcd, @function
fpuhextobcd:
    .cfi_startproc
    fildq   (%rdi)                      # Integer load is exact in extended precision
    fbstp   (%rsi)                      # Pack and pop without changing control word
    ret
    .cfi_endproc
    .size   fpuhextobcd, .-fpuhextobcd

    .section .note.GNU-stack,"",@progbits
