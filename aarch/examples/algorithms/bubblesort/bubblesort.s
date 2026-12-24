// =============================================================================
// Project:      asm-linux-maintenance
// File:         bubblesort.s
// Author:       Agguro (original demonstration, 2012)
// Description:  Show signed arrays before and after each selected algorithm.
//   Build the report in a fixed buffer sized from the selected dataset.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .equ    FIELD, 21               // 20 decimal columns and newline

    .section .data
    .balign 8
    .type   array, %object
array:
    .if     DESCENDING
    .quad   9223372036854775807, 15421441199845202, 75, 15, 0
    .quad   -854, -7854, -48545825, -9223372036854775808
    .else
    .quad   154, 2144, 119, 98, 4, 520, 2, 75, 15, 0
    .quad   -85, -4, -78, -54, -485, -458, -25, -92, -233, 720
    .quad   368, 547, 758, 8, -233, 72, -36, 854, -775, 807
    .endif
    .size   array, .-array
    .equ    COUNT, (.-array)/8

    .section .rodata
heading:
    .ascii  "Bubblesort Algorithm - Agguro 2012\nOptimization step: "
    .if     STEP == 0
    .ascii  "no optimization"
    .elseif STEP == 1
    .ascii  "n-th pass finds the n-th largest elements"
    .else
    .ascii  "no check after last swap"
    .endif
    .ascii  "\nThe UNSORTED array:\n-------------------\n"
sorted:
    .ascii  "\nThe SORTED array:\n-----------------\n"
iterations:
    .ascii  "\nNumber of iterations: "
swaps:
    .ascii  "Number of swaps     : "
finish:
    .ascii  "\n"
    .equ    REPORT_SIZE, (.-heading)+(2*COUNT+2)*FIELD

    .section .bss
    .type   report, %object
report:
    .skip   REPORT_SIZE
    .size   report, .-report

    .section .text
    .p2align 2

// Linux process entry. No arguments needed. x19 is the next report byte,
// x20 holds the array base. Exit 0 after writing the report, 1 on error.
    .global _start
    .type   _start, %function
_start:
    adr     x19, report
    adr     x20, array
    adr     x0, heading
    mov     x1, #sorted-heading
    bl      .Lcopy
    bl      .Larray
    mov     x0, x20
    mov     x1, #COUNT
    bl      bubble_sort
    mov     x21, x0
    mov     x22, x1
    adr     x0, sorted
    mov     x1, #iterations-sorted
    bl      .Lcopy
    bl      .Larray
    adr     x0, iterations
    mov     x1, #swaps-iterations
    bl      .Lcopy
    mov     x0, x21
    bl      .Lfield
    adr     x0, swaps
    mov     x1, #finish-swaps
    bl      .Lcopy
    mov     x0, x22
    bl      .Lfield
    mov     w0, #10
    strb    w0, [x19]
    adr     x1, report
    mov     x2, #REPORT_SIZE
.Lwrite:
    mov     x0, #STDOUT
    mov     x8, #SYS_WRITE
    svc     #0
    cmn     x0, #EINTR
    b.eq    .Lwrite
    cmp     x0, #0
    b.le    .Lerror
    add     x1, x1, x0
    subs    x2, x2, x0
    b.ne    .Lwrite
    mov     x0, #0
    b       .Lexit
.Lerror:
    mov     x0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

// Private helpers advance x19 in report. Copy x1 positive bytes from x0.
// The fixed labels are disjoint from report. Clobbers x0-x2 and NZCV.
    .type   .Lcopy, %function
.Lcopy:
    ldrb    w2, [x0], #1
    strb    w2, [x19], #1
    subs    x1, x1, #1
    b.ne    .Lcopy
    ret
    .size   .Lcopy, .-.Lcopy

// Append COUNT fields from x20. Private clobbers x0-x6, x10-x11, NZCV.
// Tail-call the last field after restoring the original return address.
    .type   .Larray, %function
.Larray:
    mov     x10, x20
    mov     x11, #COUNT
    str     x30, [sp, #-16]!
.Litem:
    ldr     x0, [x10], #8
    subs    x11, x11, #1
    b.eq    .Llast
    bl      .Lfield
    b       .Litem
.Llast:
    ldr     x30, [sp], #16
    b       .Lfield
    .size   .Larray, .-.Larray

// Append signed x0 as one right-aligned field. Clobbers x0-x6 and NZCV.
// Unsigned division accepts the magnitude of INT64_MIN without overflow.
    .type   .Lfield, %function
.Lfield:
    mov     x1, x19
    add     x19, x19, #FIELD
    sub     x2, x19, #1
    mov     w3, #10
    strb    w3, [x2]
    cmp     x0, #0
    cneg    x4, x0, mi
.Ldigit:
    udiv    x5, x4, x3
    msub    x6, x5, x3, x4
    add     w6, w6, #'0'
    strb    w6, [x2, #-1]!
    mov     x4, x5
    cbnz    x4, .Ldigit
    tbz     x0, #63, .Lpad
    mov     w6, #'-'
    strb    w6, [x2, #-1]!
.Lpad:
    cmp     x2, x1
    b.eq    .Lready
    mov     w6, #' '
    strb    w6, [x2, #-1]!
    b       .Lpad
.Lready:
    ret
    .size   .Lfield, .-.Lfield

    .section .note.GNU-stack,"",%progbits
