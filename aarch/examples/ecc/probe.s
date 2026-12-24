// =============================================================================
// Project:      asm-linux-maintenance
// File:         probe.s
// Description:  Apply an ECC routine to fixed-width records in a regular file.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .equ    BLOCK, 4096
    .ifdef  verify_bit
    .equ    RECORD, 16              // Quadword and convention
    .else
    .equ    RECORD, 8
    .endif
    .section .bss
    .balign 16
buffer:
    .skip   BLOCK
    .section .text
    .p2align 2
// Linux entry. Each little-endian record yields one byte in place.
// x19 walks input, x20 marks its end and x21 advances behind x19.
// Return 1 on incomplete records or I/O failure.
    .global _start
    .type   _start, %function
_start:
.Lread:
    mov     x0, #STDIN
    adr     x1, buffer
    mov     x2, #BLOCK
    mov     x8, #SYS_READ
    svc     #0
    cbz     x0, .Lexit
    tbnz    x0, #63, .Lbad
    tst     x0, #(RECORD-1)
    b.ne    .Lbad
    adr     x19, buffer
    add     x20, x19, x0
    mov     x21, x19
.Lrecord:
    ldr     x0, [x19], #8
    .ifdef  verify_bit
    ldr     x1, [x19], #8
    .ifdef  high_bit
    bl      checkparity63
    orr     w0, w0, w1, lsl #1      // Pack prediction alongside match
    .else
    bl      checkparity
    .endif
    .else
    .ifdef  encode
    bl      hamming84
    .else
    bl      parity64
    .endif
    .endif
    strb    w0, [x21], #1
    cmp     x19, x20
    b.lo    .Lrecord
    mov     x0, #STDOUT
    adr     x1, buffer
    sub     x2, x21, x1
    bl      write_span
    tbz     x0, #63, .Lread
.Lbad:
    mov     x0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
