// =============================================================================
// Project:      asm-linux-maintenance
// File:         probe.s
// Description:  Stream unsigned 64-bit inputs to the two Josephus functions.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .section .text
    .p2align 2

// Process entry. Read one little-endian word at a time. Return the leading
// zero count then the survivor as two words. Exit 1 on truncated input or
// syscall error. The aligned stack slot holds both results across calls.
    .global _start
    .type   _start, %function
_start:
    sub     sp, sp, #16
.Lread:
    mov     x0, #STDIN
    mov     x1, sp
    mov     x2, #8
    mov     x8, #SYS_READ
    svc     #0
    cbz     x0, .Lexit
    cmp     x0, #8
    b.ne    .Lerror
    ldr     x19, [sp]
    mov     x0, x19
    bl      nlz_bisect
    str     x0, [sp]
    mov     x0, x19
    bl      rotateLeft
    str     x0, [sp, #8]
    mov     x0, #STDOUT
    mov     x1, sp
    mov     x2, #16
    bl      write_span
    cmp     x0, #16
    b.eq    .Lread
.Lerror:
    mov     x0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
