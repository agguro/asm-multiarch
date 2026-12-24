// =============================================================================
// Project:      asm-linux-maintenance
// File:         ipv4_probe.s
// Description:  Compare both parser spellings and inverse rotations.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .section .bss
    .balign 8
record:
    .skip   32                      // 16 input bytes and two result words
    .section .text
    .p2align 2
// Echo each complete 16-byte regular-file input with its result.
// Exit one for short records, failed output or disagreeing aliases.
    .global _start
    .type   _start, %function
_start:
    adr     x19, record
.Lread:
    mov     w0, #STDIN
    mov     x1, x19
    mov     x2, #16
    mov     x8, #SYS_READ
    svc     #0
    cbz     x0, .Lexit
    cmp     x0, #16
    b.ne    .Lbad
    mov     x0, x19
    bl      ipv4_parse
    mov     x20, x0
    mov     x0, x19
    bl      IP2Hex
    cmp     x0, x20
    b.ne    .Lbad
    bl      ipv4_reverse
    mov     x21, x0
    bl      ntohd
    cmp     w0, w20
    b.ne    .Lbad
    bl      htond
    cmp     x0, x21
    b.ne    .Lbad
    stp     x20, x21, [x19, #16]
    mov     w0, #STDOUT
    mov     x1, x19
    mov     x2, #32
    bl      write_span
    cmp     x0, #32
    b.eq    .Lread
.Lbad:
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
