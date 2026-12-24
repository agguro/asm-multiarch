// =============================================================================
// Project:      asm-linux-maintenance
// File:         entry.s
// Description:  Verify the entry adapter with two arguments and one variable.
// Architecture: AArch64 | Armv8-A Linux AAPCS64 little endian
// =============================================================================

    .section .text
    .p2align 2

// main receives argc x0, argv x1 and envp x2. Return w0=37 for an
// aligned frame, arguments A B and sole K=V entry. Otherwise return 1.
// Clobbers x0, x3-x5 and NZCV. No writes or external calls.
    .global main
    .type   main, %function
main:
    mov     x3, sp
    tst     x3, #15
    b.ne    .Lfail
    cbnz    x29, .Lfail
    cmp     x0, #3
    b.ne    .Lfail
    ldr     x3, [x1, #24]
    cbnz    x3, .Lfail
    ldp     x3, x4, [x1, #8]
    ldrh    w3, [x3]
    cmp     w3, #'A'                // Also check each trailing zero
    b.ne    .Lfail
    ldrh    w4, [x4]
    cmp     w4, #'B'
    b.ne    .Lfail
    add     x3, x1, #32
    cmp     x2, x3
    b.ne    .Lfail
    ldp     x3, x4, [x2]
    cbz     x3, .Lfail
    cbnz    x4, .Lfail
    mov     w4, #0x3d4b             // K=
    movk    w4, #0x56, lsl #16      // V and terminator
    ldr     w5, [x3]
    cmp     w4, w5
    b.ne    .Lfail
    mov     w0, #37
    ret
.Lfail:
    mov     w0, #1
    ret
    .size   main, .-main

    .section .note.GNU-stack,"",%progbits
