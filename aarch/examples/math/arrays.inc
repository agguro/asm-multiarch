// =============================================================================
// Project:      asm-linux-maintenance
// File:         arrays.inc
// Description:  Show indexed sums or exercise the same kernel on guarded records.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .equ    RECORD, 1024
    .equ    AT_HWCAP, 16

    .section .bss
    .balign 64
result:
    .ifdef  probe
    .skip   RECORD
    .else
    .skip   64
    .endif

    .section .text
    .p2align 2
// Linux initial stack supplies argc, argv, envp and auxiliary vector.
// Exit 77 if a required feature is absent, 1 on malformed input or I/O error.
    .global _start
    .type   _start, %function
_start:
    .ifndef quadwords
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
    .ifndef dwords
    tbz     x4, #0, .Lunsupported
    .endif
    .ifndef counted
    tbz     x4, #1, .Lunsupported
    .endif
    .endif
    adr     x19, result
    .ifdef  probe
// Regular-file records have destination and count bytes, then three
// 320-byte slots. Check whole records so stray stores are observable.
.Lread:
    mov     w0, #STDIN
    mov     x1, x19
    mov     x2, #RECORD
    mov     x8, #SYS_READ
    svc     #0
    cbz     x0, .Lexit
    cmp     x0, #RECORD
    b.ne    .Lbad
    ldrb    w4, [x19]
    cmp     w4, #2
    b.hi    .Lbad
    ldrb    w3, [x19, #1]
    cmp     w3, #33
    b.hi    .Lbad
    add     x1, x19, #OFFSET
    mov     x5, #320
    add     x2, x1, x5
    madd    x0, x4, x5, x1
    bl      kernel
    mov     w0, #STDOUT
    mov     x1, x19
    mov     x2, #RECORD
    bl      write_span
    cmp     x0, #RECORD
    b.eq    .Lread
    b       .Lbad
    .else
    adr     x20, array_a
    adr     x21, array_b
    mov     x0, x19
    mov     x1, x20
    mov     x2, x21
    mov     x3, #count
    bl      kernel
    adr     x0, fmt_header
    bl      printf
    tbnz    w0, #31, .Lbad
    mov     x22, #0
.Lprint:
    adr     x0, fmt_val
    mov     w1, w22
    .ifdef  quadwords
    ldr     x2, [x20, x22, lsl #3]
    ldr     x3, [x21, x22, lsl #3]
    ldr     x4, [x19, x22, lsl #3]
    .else
    .ifdef  dwords
    ldr     w2, [x19, x22, lsl #2]
    .else
// Variadic binary32 operands are promoted to double in the FP bank.
    .ifdef  counted
    ldr     s0, [x20, x22, lsl #2]
    ldr     s1, [x21, x22, lsl #2]
    ldr     s2, [x19, x22, lsl #2]
    fcvt    d0, s0
    fcvt    d1, s1
    fcvt    d2, s2
    .else
    ldr     s0, [x19, x22, lsl #2]
    fcvt    d0, s0
    .endif
    .endif
    .endif
    bl      printf
    tbnz    w0, #31, .Lbad
    add     x22, x22, #1
    cmp     x22, #count
    b.lo    .Lprint
    .ifdef  msg_done
    adr     x0, msg_done
    bl      printf
    tbnz    w0, #31, .Lbad
    .endif
    mov     x0, #0
    bl      fflush
    cbnz    w0, .Lbad
    b       .Lexit
    .endif
.Lunsupported:
    mov     w0, #77
    b       .Lexit
.Lbad:
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
