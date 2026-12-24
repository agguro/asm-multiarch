// =============================================================================
// Project:      asm-linux-maintenance
// File:         sort.s
// Author:       Agguro (original demonstration, 2012)
// Description:  Preserve the three archived pass bounds and XOR exchange.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .if     STEP < 0 || STEP > 2
    .error  "STEP must be 0, 1 or 2"
    .endif

    .section .text
    .p2align 2

// bubble_sort sorts x1 signed 64-bit elements in writable normal memory
// at x0. A zero count permits null. Equal values retain their order.
// Return comparisons in x0 and swaps in x1 (both modulo 2^64).
// AAPCS64 leaf, clobbers x0-x7, x9 and NZCV. No allocation or error return.
    .global bubble_sort
    .type   bubble_sort, %function
bubble_sort:
    mov     x2, x0                  // Original base for every pass
    mov     x3, x1                  // Exclusive right index bound
    mov     x0, xzr
    mov     x1, xzr
    cmp     x3, #2
    b.lo    .Ldone

.Lpass:
    mov     x4, #1                  // Right index
    mov     x5, xzr                 // Swap flag or last right index
    mov     x6, x2
.Lpair:
    ldp     x7, x9, [x6]
    add     x0, x0, #1
    cmp     x7, x9
    b.le    .Ladvance
    eor     x7, x7, x9
    eor     x9, x7, x9
    eor     x7, x7, x9
    stp     x7, x9, [x6]
    add     x1, x1, #1
    .if     STEP == 2
    mov     x5, x4
    .else
    mov     x5, #1
    .endif

.Ladvance:
    add     x6, x6, #8              // Overlap one element
    add     x4, x4, #1
    cmp     x4, x3
    b.lo    .Lpair
    cbz     x5, .Ldone
    .if     STEP == 0
    b       .Lpass
    .else
    .if     STEP == 1
    sub     x3, x3, #1              // One more maximum is final
    .else
    mov     x3, x5                  // Everything from last swap is final
    .endif
    cmp     x3, #2
    b.hs    .Lpass
    .endif
.Ldone:
    ret
    .size   bubble_sort, .-bubble_sort

    .section .note.GNU-stack,"",%progbits
