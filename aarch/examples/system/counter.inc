// =============================================================================
// Project:      asm-linux-maintenance
// File:         counter.inc
// Author:       Karsten Scheibler (original examples), 2004-AUG-09
// Description:  Fixed counter and one-digit hexadecimal observation.
// Architecture: AArch64 | Armv8-A Linux process entry
// =============================================================================

    .include "page.inc"
    .section .data
line:
    .ascii  "ebx: 00h\n"
    .equ    LINE_LEN, .-line
    .section .rodata
digits:
    .ascii  "0123456789ABCDEF"

    .section .text
    .p2align 2
// Fixed block. Load the selected initial value, add eight, return
// through x19. The second pass may supply w0 instead of loading it.
counter:
    mov     w0, #INITIAL
    .rept   8
    add     w0, w0, #1
    .endr
    br      x19
    .equ    COUNTER_LEN, .-counter
padding:
    nop

// Copy this counter only. x20 remains the base. Clobber x3-x5.
    .macro  prepare_counter
    adr     x20, page
    adr     x3, counter
    mov     x4, #0
.Lcopy:
    ldr     w5, [x3, x4]
    str     w5, [x20, x4]
    add     x4, x4, #4
    cmp     x4, #COUNTER_LEN
    b.lo    .Lcopy
    .endm

// Display w0 in 0..15 using the historic register label. Clobber
// x0-x3 and x8. Ignore the write result as in the original exercise.
    .macro  observe
    adr     x1, line
    adr     x2, digits
    ldrb    w3, [x2, w0, uxtw]
    strb    w3, [x1, #6]
    mov     x0, #STDOUT
    mov     x2, #LINE_LEN
    mov     x8, #SYS_WRITE
    svc     #0
    .endm
