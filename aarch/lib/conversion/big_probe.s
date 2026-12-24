// =============================================================================
// Project:      asm-linux-maintenance
// File:         big_probe.s
// Description:  Place the final source byte immediately before PROT_NONE.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .equ    SYS_MPROTECT, 226
    .equ    REGION, 65536
    .equ    MAX_INPUT, 257
    .equ    SPAN, 336               // Room for 39 limbs and guards
    .section .bss
    .balign 8
result:
    .skip   8 + SPAN
    .balign REGION
source:
    .skip   REGION
guard:
    .skip   REGION

    .section .text
    .p2align 2
// Test invalid sizes with null pointers before reading length-prefixed
// records. Echo the original source after each guarded result. Exit 1
// for protection, pointer, input or output failure.
    .global _start
    .type   _start, %function
_start:
    adr     x19, guard
    adr     x20, result
    mov     x0, x19
    mov     x1, #REGION
    mov     x2, #0
    mov     x8, #SYS_MPROTECT
    svc     #0
    cbnz    x0, .Lbad
    .irp    n, 0, 0x100000000, -1
    mov     x0, #\n
    mov     x1, #0
    mov     x2, #0
    bl      bin2bcdP_big
    cbnz    x0, .Lbad
    .endr
.Lrecord:
    mov     w0, #STDIN
    mov     x1, x20
    mov     x2, #8
    mov     x8, #SYS_READ
    svc     #0
    cbz     x0, .Lexit
    cmp     x0, #8
    b.ne    .Lbad
    ldr     x21, [x20]
    cbz     x21, .Lbad
    cmp     x21, #MAX_INPUT
    b.hi    .Lbad
    sub     x22, x19, x21
    mov     w0, #STDIN
    mov     x1, x22
    mov     x2, x21
    bl      read_exact
    cbnz    x0, .Lbad
    mov     w9, #'!'
    mov     x10, #8
.Lfill:
    strb    w9, [x20, x10]
    add     x10, x10, #1
    cmp     x10, #(8+SPAN)
    b.lo    .Lfill
    mov     x0, x21
    mov     x1, x22
    add     x23, x20, #17
    mov     x2, x23
    bl      bin2bcdP_big
    cmp     x2, x23
    b.ne    .Lbad
    cmp     x1, x22
    b.ne    .Lbad
    str     x0, [x20]
    mov     w0, #STDOUT
    mov     x1, x20
    mov     x2, #(8+SPAN)
    bl      write_span
    tbnz    x0, #63, .Lbad
    mov     w0, #STDOUT
    mov     x1, x22
    mov     x2, x21
    bl      write_span
    tbz     x0, #63, .Lrecord
.Lbad:
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
