# =============================================================================
# Project:      asm-linux-maintenance
# File:         version_fixture.s
# Description:  Supply a synthetic version string for isolated ABI tests.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .rodata
version:
    .asciz  "fixture-8.5"

    .section .text

# Function:     mysql_get_client_info
# Input:        None.
# Output:       rax = pointer to a static version string.
# Clobbers:     rax.
    .global mysql_get_client_info
    .type   mysql_get_client_info, @function
mysql_get_client_info:
    leaq    version(%rip), %rax
    ret
    .size   mysql_get_client_info, .-mysql_get_client_info

    .section .note.GNU-stack,"",@progbits
