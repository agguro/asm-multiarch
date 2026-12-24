# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Karsten Scheibler, 2004-AUG-09 (original)
# Description:  Compare the original and shortened counter.
# Architecture: RISC-V 64 | RV64GC Linux process entry
# Source:       https://asm.sourceforge.net/articles/smc.html
# =============================================================================

    .equ    INITIAL, 5
    .include "counter.inc"

# No inputs. Use s1 as a continuation, switching it after the first
# observation. Exit zero after both results and one on protection error.
    .global _start
    .type   _start, @function
_start:
    prepare_counter
    protect READ_EXEC
    lla     s1, .Lchange
    jr      s2
.Lchange:
    observe
    protect READ_WRITE
    lla     a3, padding
    lw      a4, 0(a3)
# Skip the initial LI and the first five additions.
    sw      a4, 0(s2)
    sw      a4, 4(s2)
    sw      a4, 8(s2)
    sw      a4, 12(s2)
    sw      a4, 16(s2)
    sw      a4, 20(s2)
    protect READ_EXEC
    lla     s1, .Ldone
    li      a0, 0
    jr      s2
.Ldone:
    observe
    finish
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
