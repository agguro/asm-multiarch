// =============================================================================
// Project:      asm-linux-maintenance
// File:         print_uint8array.s
// Description:  Format unsigned bytes with optional wrapping and minimum width two.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .equ    EOVERFLOW, 75
    .section .text
    .p2align 2
// w0 descriptor, x1 bytes, x2 length, x3 items per line (zero disables LF).
// Return zero or negative errno after a possible prefix. Clobber volatile
// state. The final 16 stack bytes hold digits, a space and optional LF.
    .global print_uint8array
    .type   print_uint8array, %function
print_uint8array:
    .cfi_startproc
    stp     x29, x30, [sp, #-80]!
    .cfi_adjust_cfa_offset 80
    .cfi_offset 29, -80
    .cfi_offset 30, -72
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    .cfi_offset 19, -64
    .cfi_offset 20, -56
    stp     x21, x22, [sp, #32]
    .cfi_offset 21, -48
    .cfi_offset 22, -40
    str     x23, [sp, #48]
    .cfi_offset 23, -32
    mov     w19, w0
    mov     x20, x1
    mov     x21, x2
    mov     x22, x3
    mov     x23, #0
    cbz     x21, .Ldone
.Litem:
    ldrb    w0, [x20], #1
    add     x1, sp, #64
    mov     x2, #14
    bl      u64toa
    cbnz    x0, .Loverflow
    mov     w9, #' '
    strb    w9, [sp, #78]
    cmp     x2, #1
    b.ne    .Lspace
    strb    w9, [x1, #-1]!          // Only a single digit needs padding
    add     x2, x2, #1
.Lspace:
    add     x2, x2, #1
    sub     x21, x21, #1
    cbz     x22, .Lemit
    add     x23, x23, #1
    cmp     x23, x22
    b.eq    .Lnewline
    cbnz    x21, .Lemit
.Lnewline:
    mov     w9, #10                 // Full row or last partial row
    strb    w9, [sp, #79]
    add     x2, x2, #1
    mov     x23, #0
.Lemit:
    mov     w0, w19
    bl      write_span
    tbnz    x0, #63, .Lreturn
    cbnz    x21, .Litem
.Ldone:
    mov     x0, #0
    b       .Lreturn
.Loverflow:
    mov     x0, #-EOVERFLOW
.Lreturn:
    ldr     x23, [sp, #48]
    .cfi_restore 23
    ldp     x21, x22, [sp, #32]
    .cfi_restore 21
    .cfi_restore 22
    ldp     x19, x20, [sp, #16]
    .cfi_restore 19
    .cfi_restore 20
    ldp     x29, x30, [sp], #80
    .cfi_restore 29
    .cfi_restore 30
    .cfi_adjust_cfa_offset -80
    ret
    .cfi_endproc
    .size   print_uint8array, .-print_uint8array

    .section .note.GNU-stack,"",%progbits
