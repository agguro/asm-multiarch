// =============================================================================
// Project:      asm-linux-maintenance
// File:         length_test.s
// Description:  Exercise each length routine just before inaccessible memory.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .equ    SYS_MPROTECT, 226
    .equ    AT_HWCAP, 16
    .equ    HWCAP_ASIMD, 2
    .equ    REGION, 65536           // Multiple of all Linux arm64 page sizes
    .equ    LENGTHS, 258

    .section .bss
    .balign REGION
buffer:
    .skip   REGION
guard:
    .skip   REGION

    .section .text
    .p2align 2

// Process entry reads auxv from the Linux initial stack. Exit 0 for
// agreement, 1 for mismatch, 2 on protection failure, 77 without ASIMD.
// Preserve the test state across calls in x19-x23.
    .global _start
    .type   _start, %function
_start:
    ldr     x1, [sp]
    add     x2, sp, #16             // Skip argc and argv terminator
    add     x2, x2, x1, lsl #3
.Lenv:
    ldr     x3, [x2], #8
    cbnz    x3, .Lenv
.Laux:
    ldp     x3, x4, [x2], #16
    cbz     x3, .Lunsupported
    cmp     x3, #AT_HWCAP
    b.ne    .Laux
    tst     x4, #HWCAP_ASIMD
    b.eq    .Lunsupported

    adr     x0, guard
    mov     x1, #REGION
    mov     x2, #0                  // PROT_NONE
    mov     x8, #SYS_MPROTECT
    svc     #0
    cbnz    x0, .Lerror
    adr     x19, guard
    mov     x20, #16
    mov     x23, sp
.Lposition:
    sub     x19, x19, #1
    // Fill the last 512 bytes with ones to exercise borrow propagation.
    adr     x1, guard
    sub     x2, x1, #512
    mov     x3, #0x0101010101010101
.Lfill:
    str     x3, [x2], #8
    cmp     x2, x1
    b.lo    .Lfill
    strb    wzr, [x19]
    mov     x21, #0
.Lcase:
    sub     x22, x19, x21
    strb    wzr, [x22, #-1]         // False match in the first block
    mov     x0, x22
    bl      strlen
    cmp     x0, x21
    b.ne    .Lfail
    mov     x0, x22
    bl      strlen32
    cmp     x0, x21
    b.ne    .Lfail
    mov     x0, x22
    bl      strlen_neon
    cmp     x0, x21
    b.ne    .Lfail
    cmp     sp, x23
    b.ne    .Lfail
    mov     w1, #0x80               // Grow the next string backwards
    strb    w1, [x22, #-1]
    add     x21, x21, #1
    cmp     x21, #LENGTHS
    b.lo    .Lcase
    subs    x20, x20, #1
    b.ne    .Lposition
    mov     x0, #0
    b       .Lexit
.Lunsupported:
    mov     x0, #77
    b       .Lexit
.Lerror:
    mov     x0, #2
    b       .Lexit
.Lfail:
    mov     x0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
