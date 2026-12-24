// =============================================================================
// Project:      asm-linux-maintenance
// File:         start_main.s
// Description:  Enter an assembly main from the Linux initial process stack.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .section .text
    .p2align 2

// Process entry. Supply argc in x0, argv in x1, envp in x2. The initial
// stack is already 16-byte aligned and BL stores the return address in LR.
// Pass main's integer return value to Linux exit without CRT cleanup.
    .global _start
    .type   _start, %function
_start:
    .cfi_startproc
    .cfi_undefined x30
    mov     x29, xzr                // End of frame chain
    ldr     x0, [sp]
    add     x1, sp, #8
    add     x2, x1, x0, lsl #3
    add     x2, x2, #8              // Skip the null argv sentinel
    bl      main
    mov     x8, #SYS_EXIT
    svc     #0
    .cfi_endproc
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
