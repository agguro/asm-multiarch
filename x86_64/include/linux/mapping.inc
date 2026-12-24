# =============================================================================
# Project:      asm-linux-maintenance
# File:         mapping.inc
# Description:  Linux x86-64 anonymous mapping and unmapping constants.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    SYS_mmap, 9
    .equ    SYS_munmap, 11
    .equ    MAP_PRIVATE, 0x02
    .equ    MAP_ANONYMOUS, 0x20
    .equ    PROT_NONE, 0
