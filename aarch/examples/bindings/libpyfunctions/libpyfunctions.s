// =============================================================================
// Project:      asm-linux-maintenance
// File:         libpyfunctions.s
// Author:       agguro (original Python example)
// Description:  Return the low half of a square from a position-independent DSO.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2

// square takes uint64_t x0 and returns x0*x0 modulo 2^64 in x0.
// The original GOT variant saves a nonvolatile register to demonstrate
// addressing in a shared object. Neither variant changes NZCV or other
// registers on return. No error result or external dependencies.
    .global square
    .type   square, %function
square:
    .cfi_startproc
    stp     x29, x30, [sp, #-32]!
    .cfi_def_cfa_offset 32
    .cfi_offset x29, -32
    .cfi_offset x30, -24
    mov     x29, sp
    str     x19, [sp, #16]
    .cfi_offset x19, -16
    .if     WITH_GOT
    adrp    x19, _GLOBAL_OFFSET_TABLE_
    add     x19, x19, :lo12:_GLOBAL_OFFSET_TABLE_
    .endif
    mul     x0, x0, x0
    ldr     x19, [sp, #16]
    .cfi_restore x19
    ldp     x29, x30, [sp], #32
    .cfi_restore x29
    .cfi_restore x30
    .cfi_def_cfa_offset 0
    ret
    .cfi_endproc
    .size   square, .-square

    .section .note.GNU-stack,"",%progbits
