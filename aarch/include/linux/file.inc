// =============================================================================
// Project:      asm-linux-maintenance
// File:         file.inc
// Description:  Native Linux file calls, openat flags and struct stat offsets.
// Architecture: AArch64 | Armv8-A Linux LP64
// =============================================================================

    .equ    SYS_OPENAT, 56
    .equ    SYS_CLOSE, 57
    .equ    SYS_FSTAT, 80
    .equ    AT_FDCWD, -100
    .equ    O_CLOEXEC, 0x80000
    .equ    O_NOFOLLOW, 0x8000      // asm/fcntl.h overrides the generic flag
    .equ    O_NONBLOCK, 0x800
    .equ    STAT_MODE, 16
    .equ    STAT_SIZE, 48
    .equ    STAT_BYTES, 128
    .equ    S_IFMT, 0xf000
    .equ    S_IFREG, 0x8000
