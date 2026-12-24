// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Author:       Roberto Aguas Guerreiro [agguro]
// Description:  Check ASIMD before calling the sample printer.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .section .text
    .p2align 2
// Exit 77 if the display converter is unavailable. Test consumers
// verify display-order results before returning chaos_run status.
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
    tbz     x11, #1, .Lunsupported
    .ifdef  verify
    adr     x19, vectors
    mov     w20, #4
.Lcheck:
    ldr     x0, [x19], #8
    movi    v0.16b, #42
    movi    v1.16b, #42
    movi    v2.16b, #42
    bl      qwordbin2hexascii
    ldp     x9, x10, [x19], #16
    cmp     x0, x9
    b.ne    .Lbad
    cmp     x1, x10
    b.ne    .Lbad
    .ifndef chaos_volatile
    movi    v3.16b, #42
    .irp    reg, v0.16b, v1.16b, v2.16b
    cmeq    v4.16b, \reg, v3.16b
    uminv   b4, v4.16b
    umov    w9, v4.b[0]
    cbz     w9, .Lbad
    .endr
    .endif
    subs    w20, w20, #1
    b.ne    .Lcheck
    .endif
    bl      chaos_run
    b       .Lexit
.Lbad:
    mov     w0, #2
    b       .Lexit
.Lunsupported:
    mov     w0, #77
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .ifdef  verify
    .section .rodata
    .balign 8
vectors:
    .quad   0
    .ascii  "0000000000000000"
    .quad   0x0123456789abcdef
    .ascii  "0123456789ABCDEF"
    .quad   -1
    .ascii  "FFFFFFFFFFFFFFFF"
    .quad   0xabcdef0123456789
    .ascii  "ABCDEF0123456789"
    .endif
    .section .note.GNU-stack,"",%progbits
