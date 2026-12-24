// =============================================================================
// Project:      asm-linux-maintenance
// File:         probe.s
// Description:  Exercise square through its dynamic linkage on the target.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .section .text
    .p2align 2

// Process entry. Read whole little-endian uint64 values from a regular
// input file. Write one result per input. Exit 1 for I/O or ABI errors.
    .global _start
    .type   _start, %function
_start:
    sub     sp, sp, #16
    mov     x19, #123
    mov     x29, sp
.Lread:
    mov     x0, #STDIN
    mov     x1, sp
    mov     x2, #8
    mov     x8, #SYS_READ
    svc     #0
    cbz     x0, .Lexit
    cmp     x0, #8
    b.ne    .Lerror
    ldr     x0, [sp]
    bl      square
    cmp     x19, #123
    b.ne    .Lerror
    cmp     sp, x29
    b.ne    .Lerror
    str     x0, [sp]
    mov     x0, #STDOUT
    mov     x1, sp
    mov     x2, #8
    bl      write_span
    cmp     x0, #8
    b.eq    .Lread
.Lerror:
    mov     x0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
