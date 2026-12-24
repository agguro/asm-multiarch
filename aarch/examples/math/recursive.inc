// =============================================================================
// Project:      asm-linux-maintenance
// File:         recursive.inc
// Description:  Parse one decimal argument and time Agguro's recursive routines.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "../timed.inc"
suffix:
    .ascii  " secs\n"
    .equ    suffix_len, .-suffix

    .section .text
    .p2align 2
// Linux entry. Retain the argument in x19 and result in x20. Invalid
// usage is a help request. Clock and output errors exit with status 1.
    .global _start
    .type   _start, %function
_start:
    ldr     x0, [sp]
    cmp     x0, #2
    b.ne    .Lusage
    ldr     x1, [sp, #16]
    mov     w19, wzr
    mov     w2, wzr
    mov     w3, #10
.Lparse:
    ldrb    w0, [x1], #1
    cbz     w0, .Lend
    add     w2, w2, #1
    cmp     w2, #2
    b.hi    .Lusage
    sub     w0, w0, #'0'
    cmp     w0, #9
    b.hi    .Lusage
    madd    w19, w19, w3, w0
    b       .Lparse
.Lend:
    cbz     w2, .Lusage
    cmp     w19, #limit
    b.hi    .Lusage
    timestamp begin_time
    mov     x0, x19
    bl      calculate
    mov     x20, x0
    timestamp end_time
    .if     prefix_len
    literal prefix
    .endif
    number  x19
    literal separator
    number  x20
    literal elapsed
    duration
    literal suffix
    b       .Lok
.Lusage:
    literal usage
.Lok:
    mov     w0, wzr
    b       .Lexit
.Lerror:
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
