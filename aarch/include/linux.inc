// =============================================================================
// Project:      asm-linux-maintenance
// File:         linux.inc
// Description:  Linux AArch64 syscall numbers for svc #0 and standard streams.
// Architecture: AArch64 | Linux LP64
// =============================================================================

    .equ    SYS_READ, 63
    .equ    SYS_WRITE, 64
    .equ    SYS_EXIT, 93
    .equ    STDIN, 0
    .equ    STDOUT, 1
    .equ    EINTR, 4
