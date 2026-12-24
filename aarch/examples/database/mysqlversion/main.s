// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Return the client version report status to the entry adapter.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "../version.inc"

// AAPCS64 main ignores argc, argv and envp. Tail-call the reporter so its
// integer status in w0 returns directly to _start. Volatile state may change.
    .global main
    .type   main, %function
main:
    b       version_report
    .size   main, .-main

    .section .note.GNU-stack,"",%progbits
