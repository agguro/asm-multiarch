// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Author:       Karsten Scheibler, 2004-AUG-09 (original)
// Description:  Compare the original and shortened counter.
// Architecture: AArch64 | Armv8-A Linux process entry
// Source:       https://asm.sourceforge.net/articles/smc.html
// =============================================================================

    .equ    INITIAL, 5
    .include "counter.inc"

// No inputs. Use x19 as a continuation, switching it after the first
// observation. Exit zero after both results and one on protection error.
    .global _start
    .type   _start, %function
_start:
    prepare_counter
    protect READ_EXEC
    adr     x19, .Lchange
    br      x20
.Lchange:
    observe
    protect READ_WRITE
    adr     x3, padding
    ldr     w4, [x3]
    // Skip the initial MOV and the first five additions.
    stp     w4, w4, [x20]
    stp     w4, w4, [x20, #8]
    stp     w4, w4, [x20, #16]
    protect READ_EXEC
    adr     x19, .Ldone
    mov     w0, #0
    br      x20
.Ldone:
    observe
    finish
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
