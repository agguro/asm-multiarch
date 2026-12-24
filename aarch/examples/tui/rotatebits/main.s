// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Compare significant-word rotation with signed field rotation.
// Reference:    Hacker's Delight (leading zeros in the archive algorithm).
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .section .bss
bits:
    .skip   65

    .if     ARCHIVE
    .equ    VALUE, 10856
    .else
    .equ    VALUE, 0xff64
    .equ    WIDTH, 6
    .section .rodata
original:
    .asciz  "Original:       "
left:
    .asciz  "\nRotate 3 Left:  "
right:
    .asciz  "\nRotate 2 Right: "
newline:
    .asciz  "\n"

    .macro  label_text address
    adr     x1, \address
    mov     w0, #STDOUT
    bl      print_stringz
    tbnz    x0, #63, .Lerror
    .endm
    .endif

    .section .text
    .p2align 2
// Print x0 as 64 bits and LF (archive) or six low bits (subtree).
// Return count or negative errno. Clobbers volatile state and bits.
    .type   show_bits, %function
show_bits:
    adr     x1, bits
    .if     ARCHIVE
    mov     x2, #0
    mov     w3, #'0'
.Ldigit:
    adds    x0, x0, x0              // Emit the next high bit through carry
    adc     w4, w3, wzr
    strb    w4, [x1, x2]
    add     x2, x2, #1
    cmp     x2, #64
    b.lo    .Ldigit
    mov     w4, #10
    strb    w4, [x1, #64]
    mov     x2, #65
    mov     w0, #STDOUT
    b       write_span
    .else
    stp     x29, x30, [sp, #-16]!
    mov     x29, sp
    mov     x2, #WIDTH
    bl      u64tobin
    mov     x1, x0
    ldp     x29, x30, [sp], #16
    mov     w0, #STDOUT
    b       print_stringz
    .endif
    .size   show_bits, .-show_bits

// Linux entry, fixed sample values. Exit 1 on output error.
    .global _start
    .type   _start, %function
_start:
    .if     !ARCHIVE
    label_text original
    .endif
    mov     x0, #VALUE
    bl      show_bits
    tbnz    x0, #63, .Lerror
    .if     ARCHIVE
    mov     x0, #VALUE
    bl      rotateLeft
    .else
    label_text left
    mov     x0, #VALUE
    mov     x1, #WIDTH
    mov     x2, #3
    bl      srol
    bl      show_bits
    tbnz    x0, #63, .Lerror
    label_text right
    mov     x0, #VALUE              // Restart both directions at the original
    mov     x1, #WIDTH
    mov     x2, #2
    bl      sror
    .endif
    bl      show_bits
    tbnz    x0, #63, .Lerror
    .if     !ARCHIVE
    label_text newline
    .endif
    mov     w0, #0
    b       .Lexit
.Lerror:
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
