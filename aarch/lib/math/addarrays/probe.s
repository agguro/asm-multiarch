// =============================================================================
// Project:      asm-linux-maintenance
// File:         probe.s
// Description:  Exercise aligned additions and both exact aliases.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .equ    AT_HWCAP, 16
    .equ    RECORD, 256

    .section .bss
    .balign 32
storage:
    .skip   RECORD

    .section .text
    .p2align 2
// Read 256-byte regular-file records. Byte zero selects destination
// 0, 1 or 2. Return the complete storage after each call. Exit 77 if
// capability checks fail, 1 on invalid records or failed I/O.
    .global _start
    .type   _start, %function
_start:
    ldr     x1, [sp]
    add     x2, sp, #16
    add     x2, x2, x1, lsl #3
.Lenv:
    ldr     x3, [x2], #8
    cbnz    x3, .Lenv
.Laux:
    ldp     x3, x4, [x2], #16
    cbz     x3, .Lunsupported
    cmp     x3, #AT_HWCAP
    b.ne    .Laux
    tbz     x4, #0, .Lunsupported   // HWCAP_FP
    .ifdef  neon
    tbz     x4, #1, .Lunsupported   // HWCAP_ASIMD
    .endif
    adr     x19, storage
.Lnext:
    mov     w0, #STDIN
    mov     x1, x19
    mov     x2, #RECORD
    mov     x8, #SYS_READ
    svc     #0
    cbz     x0, .Lexit
    cmp     x0, #RECORD
    b.ne    .Lbad
    ldrb    w3, [x19]
    cmp     w3, #2
    b.hi    .Lbad
    add     x1, x19, #32
    add     x2, x1, #64
    add     x0, x1, x3, lsl #6
    bl      AddArrays
    mov     w0, #STDOUT
    mov     x1, x19
    mov     x2, #RECORD
    bl      write_span
    cmp     x0, #RECORD
    b.eq    .Lnext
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
