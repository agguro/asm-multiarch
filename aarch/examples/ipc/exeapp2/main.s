// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Pass hello and world to the argument inspection program.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .rodata
filename:
    .ifdef  staging
    .asciz  "./arguments"
    .else
    .asciz  "arguments"
    .endif
    .equ    filename_len, .-filename
first:
    .asciz  "hello"
second:
    .asciz  "world"

    .macro  vectors
    adr     x0, filename
    adr     x1, first
    adr     x2, second
    stp     x0, x1, [sp, #-32]!
    stp     x2, xzr, [sp, #16]
    mov     x1, sp
    add     x2, sp, #24             // Share argv terminator with empty envp
    .endm
    .include "../exec.inc"
