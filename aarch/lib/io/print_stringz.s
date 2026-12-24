// =============================================================================
// Project:      asm-linux-maintenance
// File:         print_stringz.s
// Description:  Send a terminated byte string without the trailing zero.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2

// print_stringz takes descriptor w0 and readable terminated bytes at x1.
// Return length or negative errno in x0, with possible partial output.
// Clobbers AAPCS64 caller-saved registers and NZCV. See strlen for reads.
    .global print_stringz
    .type   print_stringz, %function
print_stringz:
    .cfi_startproc
    stp     x29, x30, [sp, #-32]!
    .cfi_def_cfa_offset 32
    .cfi_offset x29, -32
    .cfi_offset x30, -24
    mov     x29, sp
    stp     x0, x1, [sp, #16]
    mov     x0, x1
    bl      strlen
    mov     x2, x0
    ldp     x0, x1, [sp, #16]
    ldp     x29, x30, [sp], #32
    .cfi_restore x29
    .cfi_restore x30
    .cfi_def_cfa_offset 0
    b       write_span              // Tail call with original return address
    .cfi_endproc
    .size   print_stringz, .-print_stringz

    .section .note.GNU-stack,"",%progbits
