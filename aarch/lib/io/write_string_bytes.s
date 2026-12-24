// =============================================================================
// Project:      asm-linux-maintenance
// File:         write_string_bytes.s
// Description:  Traverse a NUL-terminated string using one-byte writes.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2
// Descriptor w0, terminated bytes x1. Return zero or negative errno
// after a possible prefix. Clobbers AAPCS64 volatile state.
    .global write_string_bytes
    .type   write_string_bytes, %function
write_string_bytes:
    .cfi_startproc
    stp     x29, x30, [sp, #-32]!
    .cfi_adjust_cfa_offset 32
    .cfi_offset 29, -32
    .cfi_offset 30, -24
    mov     x29, sp
    str     w0, [sp, #16]
.Lbyte:
    ldrb    w0, [x1]
    cbz     w0, .Ldone
    str     x1, [sp, #24]
    ldr     w0, [sp, #16]
    mov     x2, #1
    bl      write_span
    ldr     x1, [sp, #24]
    add     x1, x1, #1
    tbz     x0, #63, .Lbyte
.Ldone:
    ldp     x29, x30, [sp], #32
    .cfi_restore 29
    .cfi_restore 30
    .cfi_adjust_cfa_offset -32
    ret
    .cfi_endproc
    .size   write_string_bytes, .-write_string_bytes

    .section .note.GNU-stack,"",%progbits
