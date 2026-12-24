// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Return the linked text section as an attachment named data.bin.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .section .rodata
header:
    .ascii  "Content-type: application/octet-stream\n"
    .ascii  "Content-Disposition: attachment; filename=\"data.bin\"\n\n"
    .equ    HEADER_LEN, .-header

    .section .text
    .p2align 2

// Process entry without arguments. Send headers and code bytes to stdout.
// Exit 1 for a returned write error or zero after both transfers.
    .global _start
    .type   _start, %function
_start:
    mov     x0, #STDOUT
    adr     x1, header
    mov     x2, #HEADER_LEN
    bl      write_span
    tbnz    x0, #63, .Lexit

    // Link main first. The default GNU ld script defines _etext after
    // write_span, so the attachment includes the output routine itself.
    mov     x0, #STDOUT
    adr     x1, _start
    adr     x2, _etext
    sub     x2, x2, x1
    bl      write_span
.Lexit:
    lsr     x0, x0, #63
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
