// =============================================================================
// Project:      asm-linux-maintenance
// File:         probe.s
// Description:  Return four typed samples and the direct hook output.
// Architecture: AArch64 | Armv8-A Linux AAPCS64 with FP
// =============================================================================

    .include "linux.inc"
    .section .bss
    .balign 8
record:
    .skip   48                      // Seed, hook and four result slots
    .section .text
    .p2align 2
// Read 16-byte regular-file records. Exit 77 if HWCAP_FP is absent,
// one on short records or failed output, zero on clean EOF.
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
    ldp     x9, x11, [x10], #16
    cbz     x9, .Lunsupported
    cmp     x9, #16
    b.ne    .Laux
    tbz     x11, #0, .Lunsupported
    adr     x19, record
.Lread:
    mov     w0, #STDIN
    mov     x1, x19
    mov     x2, #16
    mov     x8, #SYS_READ
    svc     #0
    cbz     x0, .Lexit
    cmp     x0, #16
    b.ne    .Lbad
    ldr     x0, [x19]
    bl      init_entropy
    str     x0, [x19]
    .ifdef  external_hook
    ldr     x0, [x19, #8]
    bl      set_word
    .endif
    bl      _do_math
    str     x0, [x19, #8]
    bl      get_random_int64
    str     x0, [x19, #16]
    bl      get_random_int32
    str     x0, [x19, #24]
    bl      get_random_float32
    str     s0, [x19, #32]
    bl      get_random_float64
    str     d0, [x19, #40]
    mov     w0, #STDOUT
    mov     x1, x19
    mov     x2, #48
    bl      write_span
    cmp     x0, #48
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
