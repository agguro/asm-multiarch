// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Pack sixteen decimal nines before printing the hint.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .section .rodata
    .balign 8
sample:
    .quad   9999999999999999
message:
    .ascii  "This program must be viewed in a debugger.\n"
    .equ    MESSAGE_BYTES, .-message

    .section .text
    .p2align 2

// Process entry, no arguments. At inspect_result x0 holds the packed result.
// Print only the archive prompt. Exit 1 on output error, otherwise 0.
    .global _start
    .type   _start, %function
_start:
    adr     x0, sample
    ldr     x0, [x0]
    bl      Bin2bcd
inspect_result:
    mov     x0, #STDOUT
    adr     x1, message
    mov     x2, #MESSAGE_BYTES
    bl      write_span
    lsr     x0, x0, #63
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
