# =============================================================================
# Project:      asm-linux-maintenance
# File:         shared.s
# Source:       nasm-archive/examples/libraries/shared/shared.asm
# Description:  Contrast exported, local and external data in a shared object.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .data
    .global versionstring1
    .type   versionstring1, @object
versionstring1:
    .asciz  "sharedlib version 1.0.0.0 by agguro residing in .data section of program\n"
    .size   versionstring1, .-versionstring1

# A dynamic relocation initializes this pointer before RELRO protection.
    .section .data.rel.ro,"aw",@progbits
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
# Local helper. Return the relocated address of the external guint in a0.
    .type   .Lmajor_pointer, @function
.Lmajor_pointer:
    lla     a0, .Lmajor
    ld      a0, 0(a0)
    ret
    .size   .Lmajor_pointer, .-.Lmajor_pointer

# getversion takes no arguments. Return the unsigned GLib major in a0,
# or zero on disagreement. Clobber a0, a1.
    .global getversion
    .type   getversion, @function
getversion:
    addi    sp, sp, -16
    sd      ra, 8(sp)
    call    .Lmajor_pointer
    ld      ra, 8(sp)
    addi    sp, sp, 16
    lwu     a1, 0(a0)               # Only four bytes belong to guint
    la      a0, glib_major_version
    lwu     a0, 0(a0)
    beq     a0, a1, 1f
    li      a0, 0
1:
    ret
    .size   getversion, .-getversion

# No arguments. Return the borrowed writable string in a0 via the GOT.
    .global getversionstring1
    .type   getversionstring1, @function
getversionstring1:
    la      a0, versionstring1
    ret
    .size   getversionstring1, .-getversionstring1

# No arguments. Return the local read-only string in a0.
    .global getversionstring2
    .type   getversionstring2, @function
getversionstring2:
    lla     a0, .Lversionstring2
    ret
    .size   getversionstring2, .-getversionstring2

# No arguments. Both printers tail-call printf and return its signed
# result in a0. Treat percent signs as data. Clobber volatile registers.
    .global printversionstring1
    .type   printversionstring1, @function
printversionstring1:
    la      a1, versionstring1
    lla     a0, .Lformat
    tail    printf
    .size   printversionstring1, .-printversionstring1

    .global printversionstring2
    .type   printversionstring2, @function
printversionstring2:
    lla     a1, .Lversionstring2
    lla     a0, .Lformat
    tail    printf
    .size   printversionstring2, .-printversionstring2

    .section .note.GNU-stack,"",@progbits
