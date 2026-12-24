# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Invoke the version reporter directly from Linux process entry.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "../version.inc"

# Process entry without arguments. Pass the reporter's a0 status to exit.
    .global _start
    .type   _start, @function
_start:
    call    version_report
    call    exit
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
