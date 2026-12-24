# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Return the client version report status to the entry adapter.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "../version.inc"

# LP64D main ignores argc, argv and envp. Tail-call the reporter so its
# integer status in a0 returns directly to _start. Volatile state may change.
    .global main
    .type   main, @function
main:
    j       version_report
    .size   main, .-main

    .section .note.GNU-stack,"",@progbits
