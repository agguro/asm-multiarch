// =============================================================================
// Project:      asm-linux-maintenance
// File:         conversion_probe.s
// Description:  Call a fixed-width converter for each regular-file record.
// Memory Layout:
//   Header: method and output offset (two words), 32 input bytes.
//   Output: two 64-bit words and 128 guarded destination bytes.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .equ    SINGLE, 0
    .equ    PAIR, 1
    .equ    VECTOR, 2
    .equ    SIMD_PAIR, 3
    .equ    POINTER_PAIR, 4
    .equ    STORE, 5
    .equ    INDIRECT, 6
    .equ    BUFFERS, 7
    .equ    AT_HWCAP, 16
    .equ    RECORD, 192

    .section .rodata
    .balign 8
    .macro  entry name, mode
    .word   \name - methods, \mode
    .endm
methods:
    .include "methods.inc"
    .equ    METHOD_COUNT, (. - methods) / 8

    .section .bss
    .balign 64
storage:
    .skip   RECORD

    .section .text
    .p2align 2
// Read complete records and return only the output area. Exit 1 for
// invalid input or I/O, 77 for a requested vector entry without ASIMD.
    .global _start
    .type   _start, %function
_start:
    ldr     x9, [sp]
    add     x10, sp, #16
    add     x10, x10, x9, lsl #3
.Lenv:
    ldr     x9, [x10], #8
    cbnz    x9, .Lenv
.Laux:
    ldp     x9, x20, [x10], #16
    cbz     x9, .Lbad
    cmp     x9, #AT_HWCAP
    b.ne    .Laux
    adr     x19, storage
    adr     x21, methods
    mov     x23, sp
.Lread:
    mov     w0, #STDIN
    mov     x1, x19
    mov     x2, #RECORD
    mov     x8, #SYS_READ
    svc     #0
    cbz     x0, .Lexit
    cmp     x0, #RECORD
    b.ne    .Lbad
    ldp     x9, x10, [x19]
    cmp     x9, #METHOD_COUNT
    b.hs    .Lbad
    cmp     x10, #32
    b.hi    .Lbad
    add     x11, x21, x9, lsl #3
    ldrsw   x12, [x11]
    add     x12, x21, x12
    ldr     w22, [x11, #4]
    ldp     x0, x1, [x19, #16]
    cmp     w22, #SIMD_PAIR
    b.ne    .Lmode
    tbz     x20, #1, .Lunsupported
    mov     w22, #PAIR
.Lmode:
    add     x13, x19, #64
    add     x13, x13, x10
    cmp     w22, #POINTER_PAIR
    b.ne    .Lstore
    mov     x0, x13
    add     x1, x19, #16
    mov     w22, #PAIR
    b       .Lcall
.Lstore:
    cmp     w22, #INDIRECT
    b.ne    .Ldirect
    mov     x8, x13
    mov     w22, #STORE
    b       .Lcall
.Ldirect:
    cmp     w22, #BUFFERS
    b.ne    .Lvalue
    add     x0, x19, #17            // Deliberately unaligned source
    mov     w22, #STORE
.Lvalue:
    cmp     w22, #STORE
    b.ne    .Lvector
    mov     x1, x13
    b       .Lcall
.Lvector:
    cmp     w22, #VECTOR
    b.ne    .Lcall
    tbz     x20, #1, .Lunsupported
    ldp     q0, q1, [x19, #16]
    mov     x0, x13
.Lcall:
    blr     x12
    cmp     sp, x23
    b.ne    .Lbad
    cmp     w22, #VECTOR
    b.eq    .Lwrite
    cmp     w22, #STORE
    b.eq    .Lwrite
    str     x0, [x19, #48]
    cmp     w22, #PAIR
    b.ne    .Lwrite
    str     x1, [x19, #56]
.Lwrite:
    mov     w0, #STDOUT
    add     x1, x19, #48
    mov     x2, #(RECORD-48)
    bl      write_span
    cmp     x0, #(RECORD-48)
    b.eq    .Lread
.Lbad:
    mov     w0, #1
    b       .Lexit
.Lunsupported:
    mov     w0, #77
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
