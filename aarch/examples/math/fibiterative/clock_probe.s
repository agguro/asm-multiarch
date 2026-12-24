// =============================================================================
// Project:      asm-linux-maintenance
// File:         clock_probe.s
// Description:  Inject deterministic timestamps into the shared duration macro.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "../timed.inc"
    .section .text
    .p2align 2
// Linux entry. Read two consecutive timespec records from a regular
// file. Print elapsed seconds or return 1 for backwards time or I/O error.
    .global _start
    .type   _start, %function
_start:
    mov     w0, #STDIN
    adr     x1, begin_time
    mov     x2, #32
    mov     x8, #SYS_READ
    svc     #0
    cmp     x0, #32
    b.ne    .Lerror
    duration
    mov     w0, wzr
    b       .Lexit
.Lerror:
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
