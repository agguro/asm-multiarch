// =============================================================================
// Project:      asm-linux-maintenance
// File:         probe.s
// Description:  Verify external data, borrowed addresses and literal printing.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .rodata
replacement:
    .asciz  "100%\n"
    .section .text
    .p2align 2
// Process entry. Mutate only this process's copy of the exported array.
// Pass zero to libc exit after all checks, one on any mismatch.
    .global _start
    .type   _start, %function
_start:
    bl      getversion
    adrp    x1, :got:glib_major_version
    ldr     x1, [x1, :got_lo12:glib_major_version]
    ldr     w1, [x1]
    cbz     x1, .Lfail
    cmp     x0, x1
    b.ne    .Lfail
    adrp    x19, :got:versionstring1
    ldr     x19, [x19, :got_lo12:versionstring1]
    bl      getversionstring1
    cmp     x0, x19
    b.ne    .Lfail
    bl      getversionstring2
    cbz     x0, .Lfail
    cmp     x0, x19
    b.eq    .Lfail
    mov     x20, x0
    mov     x0, x19
    bl      strlen
    mov     x21, x0
    bl      printversionstring1
    cmp     w0, w21
    b.ne    .Lfail
    mov     x0, x20
    bl      strlen
    mov     x21, x0
    bl      printversionstring2
    cmp     w0, w21
    b.ne    .Lfail
    adr     x1, replacement
    mov     x0, x19
.Lcopy:
    ldrb    w2, [x1], #1
    strb    w2, [x0], #1
    cbnz    w2, .Lcopy
    bl      printversionstring1
    cmp     w0, #5
    cset    w0, ne
    b       exit
.Lfail:
    mov     w0, #1
    b       exit
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
