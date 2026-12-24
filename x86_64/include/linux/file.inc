# =============================================================================
# Project:      asm-linux-maintenance
# File:         file.inc
# Description:  Native Linux AMD64 descriptor syscalls and stat offsets.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    SYS_open, 2
    .equ    SYS_close, 3
    .equ    SYS_fstat, 5
    .equ    O_CLOEXEC, 0x80000
    .equ    O_PATH, 0x200000

    # Native asm/stat.h layout, not the i386 compatibility structure.
    .equ    STAT_dev, 0
    .equ    STAT_ino, 8
    .equ    STAT_size, 48
    .equ    STAT_bytes, 144
