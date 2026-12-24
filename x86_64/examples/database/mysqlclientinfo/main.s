# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Print the client library version from process entry.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "../version.inc"
    .global _start
    .type   _start, @function
_start:
    call    version_report
    movl    %eax, %edi
    call    exit@PLT
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
