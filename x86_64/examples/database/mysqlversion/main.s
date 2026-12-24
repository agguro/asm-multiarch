# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Print the client library version from a returning main.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "../version.inc"

# Function:     main
# Input:        Standard SysV argc, argv and envp, ignored.
# Output:       eax = version_report status. The startup adapter exits.
# Clobbers:     Volatile registers and flags.
    .global main
    .type   main, @function
main:
    pushq   %rbp
    movq    %rsp, %rbp
    call    version_report
    popq    %rbp
    ret
    .size   main, .-main

    .section .note.GNU-stack,"",@progbits
