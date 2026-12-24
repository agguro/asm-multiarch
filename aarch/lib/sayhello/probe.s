// =============================================================================
// Project:      asm-linux-maintenance
// File:         probe.s
// Description:  Check greeting pointer alignment, stability and complete bytes.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .equ    PAYLOAD, 35
    .section .text
    .p2align 2
// Linux entry, no input. Emit the full fixture including padding.
// Exit 1 for an odd or changing pointer or failed output, otherwise 0.
    .global _start
    .type   _start, %function
_start:
    bl      sayhello
    tbnz    x0, #0, .Lfailed
    mov     x19, x0
    bl      sayhello
    cmp     x0, x19
    b.ne    .Lfailed
    mov     x1, x0
    mov     x0, #STDOUT
    mov     x2, #PAYLOAD
    bl      write_span
    cmp     x0, #PAYLOAD
    cset    w0, ne
    b       .Lexit
.Lfailed:
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
