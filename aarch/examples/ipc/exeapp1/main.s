// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Run the greeting program with an empty or named argv.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .rodata
filename:
    .asciz  "hello"
    .equ    filename_len, .-filename

// Reserve two slots. The empty environment shares the argv terminator.
    .macro  vectors
    .ifdef  named
    adr     x0, filename
    .else
    mov     x0, xzr
    .endif
    stp     x0, xzr, [sp, #-16]!
    mov     x1, sp
    add     x2, sp, #8
    .endm
    .include "../exec.inc"
