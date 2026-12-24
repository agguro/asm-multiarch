// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Invoke the version reporter directly from Linux process entry.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "../version.inc"

// Process entry without arguments. Pass the reporter's w0 status to exit.
    .global _start
    .type   _start, %function
_start:
    bl      version_report
    bl      exit
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
