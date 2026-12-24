// =============================================================================
// Project:      asm-linux-maintenance
// File:         fixture.s
// Description:  Provide only the GLib major version data for relocation tests.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .rodata
    .balign 4
    .global glib_major_version
    .type   glib_major_version, %object
glib_major_version:
    .long   2
    .size   glib_major_version, 4
    .long   -1                      // Detect accidental eight-byte loads

    .section .note.GNU-stack,"",%progbits
