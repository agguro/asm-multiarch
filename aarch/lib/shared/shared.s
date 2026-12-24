// =============================================================================
// Project:      asm-linux-maintenance
// File:         shared.s
// Source:       nasm-archive/examples/libraries/shared/shared.asm
// Description:  Contrast exported, local and external data in a shared object.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .data
    .global versionstring1
    .type   versionstring1, %object
versionstring1:
    .asciz  "sharedlib version 1.0.0.0 by agguro residing in .data section of program\n"
    .size   versionstring1, .-versionstring1

    // A dynamic relocation initializes this pointer before RELRO protection.
    .section .data.rel.ro,"aw",%progbits
    .balign 8
.Lmajor:
    .quad   glib_major_version

    .section .rodata
.Lversion_number:
    .short  1, 0, 0, 0
.Lversionstring2:
    .asciz  "sharedlib version 1.0.0.0 by agguro residing in .rodata section of library\n"
    .balign 8
.Lshort_version:
    .quad   1
.Lformat:
    .asciz  "%s"

    .section .text

    .p2align 2
// Local helper. Return the relocated address of the external guint in x0.
    .type   .Lmajor_pointer, %function
.Lmajor_pointer:
    ldr     x0, .Lmajor
    ret
    .size   .Lmajor_pointer, .-.Lmajor_pointer

// getversion takes no arguments. Return the unsigned GLib major in x0,
// or zero on disagreement. Clobber x0, x1 and flags.
    .global getversion
    .type   getversion, %function
getversion:
    stp     x29, x30, [sp, #-16]!
    mov     x29, sp
    bl      .Lmajor_pointer
    ldp     x29, x30, [sp], #16
    ldr     w1, [x0]                // Only four bytes belong to guint
    adrp    x0, :got:glib_major_version
    ldr     x0, [x0, :got_lo12:glib_major_version]
    ldr     w0, [x0]
    cmp     w0, w1
    csel    w0, w0, wzr, eq
    ret
    .size   getversion, .-getversion

// No arguments. Return the borrowed writable string in x0 via the GOT.
    .global getversionstring1
    .type   getversionstring1, %function
getversionstring1:
    adrp    x0, :got:versionstring1
    ldr     x0, [x0, :got_lo12:versionstring1]
    ret
    .size   getversionstring1, .-getversionstring1

// No arguments. Return the local read-only string in x0.
    .global getversionstring2
    .type   getversionstring2, %function
getversionstring2:
    adr     x0, .Lversionstring2
    ret
    .size   getversionstring2, .-getversionstring2

// No arguments. Both printers tail-call printf and return its signed
// result in w0. Treat percent signs as data. Clobber volatile registers.
    .global printversionstring1
    .type   printversionstring1, %function
printversionstring1:
    adrp    x1, :got:versionstring1
    ldr     x1, [x1, :got_lo12:versionstring1]
    adr     x0, .Lformat
    b       printf
    .size   printversionstring1, .-printversionstring1

    .global printversionstring2
    .type   printversionstring2, %function
printversionstring2:
    adr     x1, .Lversionstring2
    adr     x0, .Lformat
    b       printf
    .size   printversionstring2, .-printversionstring2

    .section .note.GNU-stack,"",%progbits
