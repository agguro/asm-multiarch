// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Pass one explicit environment entry to a Bash script.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .rodata
filename:
    .asciz  "test.sh"
    .equ    filename_len, .-filename
variable:
    .asciz  "TESTVAR=123456"

    .macro  vectors
    adr     x0, filename
    adr     x1, variable
    stp     x0, xzr, [sp, #-32]!
    stp     x1, xzr, [sp, #16]
    mov     x1, sp
    add     x2, sp, #16             // envp contains exactly one string
    .endm
    .include "../exec.inc"
