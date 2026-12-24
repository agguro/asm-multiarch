// =============================================================================
// Project:      asm-linux-maintenance
// File:         sleep.s
// Description:  Request a whole-second delay and expose the raw kernel status.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .equ    SYS_NANOSLEEP, 101
    .section .text
    .p2align 2
// Signed seconds in x0. Return zero or negative errno including -EINTR.
// Clobbers x1 and x8. Use a private 16-byte Linux timespec.
    .global sleep
    .type   sleep, %function
sleep:
    .cfi_startproc
    stp     x0, xzr, [sp, #-16]!
    .cfi_adjust_cfa_offset 16
    mov     x0, sp
    mov     x1, #0                  // No remaining interval or automatic retry
    mov     x8, #SYS_NANOSLEEP
    svc     #0
    add     sp, sp, #16
    .cfi_adjust_cfa_offset -16
    ret
    .cfi_endproc
    .size   sleep, .-sleep

    .section .note.GNU-stack,"",%progbits
