# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Agguro's timed MT19937-64 adaptation and the array-seeded demo.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# Source:       http://www.math.hiroshima-u.ac.jp/~m-mat/MT/emt.html
# =============================================================================

    .equ    state_size, 312
    .ifdef  wide
    .include "../mt_report.inc"

# Function:     Initialize
# Input:        rdi = seed.
# Output:       Apply the subtree's extra twist before the timed loop.
# Clobbers:     rax, rcx, rdx, rsi, r8-r11, flags.
    .type   Initialize, @function
Initialize:
    subq    $8, %rsp
    call    init_genrand64
    addq    $8, %rsp
    jmp     GenerateNumbers
    .size   Initialize, .-Initialize
    .include "../mt_decimal.inc"
    .else
    .include "array.inc"
    .endif
    .include "engine.inc"
