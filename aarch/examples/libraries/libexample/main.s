// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Source:       nasm-archive/examples/libraries/libexample.asm
// Description:  Call a static archive and inspect shared library data.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .section .data.rel.ro,"aw",%progbits
    .balign 8
version:
    .quad   versionstring1          // Dynamic loader resolves the exported object

    .section .text
    .p2align 2
// Linux entry. Print three lines, verify borrowed addresses and flush
// buffered output before raw exit. Exit 1 for any failed check.
    .global _start
    .type   _start, %function
_start:
    bl      writestring
    tbnz    x0, #63, .Lfailed
    bl      getversion
    cbz     w0, .Lfailed
    ldr     x19, version
    bl      getversionstring1
    cmp     x0, x19
    b.ne    .Lfailed
    bl      getversionstring2
    cbz     x0, .Lfailed
    cmp     x0, x19
    b.eq    .Lfailed
    bl      printversionstring1
    tbnz    w0, #31, .Lfailed
    bl      printversionstring2
    tbnz    w0, #31, .Lfailed
    mov     x0, xzr
    bl      fflush
    cmp     w0, #0
    cset    w0, ne
    b       .Lexit
.Lfailed:
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
