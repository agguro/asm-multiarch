// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Show both dword byte orders for a dotted IPv4 address.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"

    .section .rodata
usage:
    .ascii  "usage: ip2hex ipaddress\nwhere ipaddress is xxx.xxx.xxx.xxx\n"
    .equ    usage_size, .-usage

    .section .bss
lines:
    .skip   18

    .section .text
    .p2align 2
// Print both byte orders for a single argument. Invalid input
// selects usage. Failed output alone sets the exit status to one.
    .global _start
    .type   _start, %function
_start:
    ldr     x0, [sp]
    cmp     x0, #2
    b.ne    .Lusage
    ldr     x0, [sp, #16]
    bl      IP2Hex
    tbnz    x0, #63, .Lusage        // 0xffffffff is valid
    adr     x19, lines
    bl      hex_line
    bl      htond
    bl      hex_line
    adr     x1, lines
    mov     x2, #18
    b       .Lwrite
.Lusage:
    adr     x1, usage
    mov     x2, #usage_size
.Lwrite:
    mov     w0, #STDOUT
    bl      write_span
    lsr     x0, x0, #63
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

// Private helper advances x19 by nine, preserving w0 after eight
// nibble rotations. Clobbers x1–x3 and NZCV.
    .type   hex_line, %function
hex_line:
    mov     w1, #8
.Ldigit:
    ror     w0, w0, #28
    and     w2, w0, #15
    cmp     w2, #10
    add     w2, w2, #'0'
    add     w3, w2, #7
    csel    w2, w3, w2, hs
    strb    w2, [x19], #1
    subs    w1, w1, #1
    b.ne    .Ldigit
    mov     w2, #10
    strb    w2, [x19], #1
    ret
    .size   hex_line, .-hex_line

    .section .note.GNU-stack,"",%progbits
