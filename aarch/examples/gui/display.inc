// =============================================================================
// Project:      asm-linux-maintenance
// File:         display.inc
// Description:  Construct a synthetic LP64 Display without opening sockets.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .rodata
selector:
    .asciz  "SCREEN"
    .section .bss
    .balign 8
display:
    .skip   240
screens:
    .skip   256
    .section .text
    .p2align 2
    .macro  entry name
    .global \name
    .type   \name, %function
\name:
    .endm

// XOpenDisplay accepts NULL only. SCREEN selects a populated slot at
// index 0 or 1. M requests monochrome on screen zero. Return NULL when
// unset. The test owns all storage. AAPCS64 volatile state changes.
    entry   XOpenDisplay
    cbnz    x0, .Linvalid
    stp     x29, x30, [sp, #-16]!
    adr     x0, selector
    bl      getenv
    ldp     x29, x30, [sp], #16
    cbz     x0, .Lreturn
    ldrb    w1, [x0]
    cmp     w1, #'1'
    cset    x2, eq
    adr     x0, display
    mov     w3, #27
    str     w3, [x0, #16]
    str     w2, [x0, #224]
    adr     x3, screens
    str     x3, [x0, #232]
    add     x3, x3, x2, lsl #7
    mov     x4, #301
    str     x4, [x3, #16]          // Root
    mov     x4, #302
    str     x4, [x3, #72]          // Default GC
    mov     x4, #303
    str     x4, [x3, #88]          // White
    mov     x4, #304
    str     x4, [x3, #96]          // Black
    mov     w4, #640
    mov     w5, #480
    mov     w6, #24
    cbnz    w2, .Lsecond
    cmp     w1, #'M'
    b.ne    .Lgeometry
    mov     w6, #1
    b       .Lgeometry
.Lsecond:
    mov     w4, #800
    mov     w5, #600
    mov     w6, #16
.Lgeometry:
    stp     w4, w5, [x3, #24]
    str     w6, [x3, #56]
.Lreturn:
    ret
.Linvalid:
    brk     #0
    .size   XOpenDisplay, .-XOpenDisplay

// Emit a close marker so the harness can distinguish early exit.
    entry   XCloseDisplay
    adr     x1, display
    cmp     x0, x1
    b.ne    .Linvalid
    mov     x0, #2
    adr     x1, selector
    mov     x2, #1
    mov     x8, #64                 // Linux write
    svc     #0
    mov     w0, wzr
    ret
    .size   XCloseDisplay, .-XCloseDisplay
