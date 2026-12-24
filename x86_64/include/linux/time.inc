# =============================================================================
# Project:      asm-linux-maintenance
# File:         time.inc
# Description:  Linux x86-64 nanosleep syscall and native timespec fields.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    SYS_nanosleep, 35
    .equ    TS_seconds, 0
    .equ    TS_nanoseconds, 8
    .equ    TS_bytes, 16
