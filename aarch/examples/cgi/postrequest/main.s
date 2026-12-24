// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Show the declared POST length, encoded form and field table.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .include "../table.inc"
    .equ    SYS_BRK, 214
    .equ    MAX_BODY, 1048576

    .section .rodata
top:
    .ascii  "Content-type: text/html\n\n"
    .ascii  "<!DOCTYPE html><html><head><title>CGI : Get POST parameters</title></head>"
    .ascii  "<body><pre><h1>Get POST parameters</h1><br /><span>\n"
    .ascii  "CONTENT_LENGTH: <i><b>"
    .equ    top_len, .-top
length_end:
    .ascii  "</b></i> bytes.</span><br /><span>parameters stripped from HTTP header: <i><b>"
    .equ    length_end_len, .-length_end
raw_end:
    .ascii  "</b></i></span><br /><br />"
    .equ    raw_end_len, .-raw_end

    .section .text
    .p2align 2

// Process entry. Keep body, byte count and original decimal length in
// x19-x21 across writes. Exit 1 for invalid input, allocation or I/O errors.
// The process exclusively owns brk. On output failure process exit frees it.
    .global _start
    .type   _start, %function
_start:
    ldr     x0, [sp]
    add     x1, sp, #16
    add     x0, x1, x0, lsl #3
    mov     w1, #MAX_BODY
    mov     w2, wzr                 // CONTENT_LENGTH alone suffices at the CLI
    bl      cgi_read_post
    cbnz    w0, .Lbad
    mov     x19, x1
    mov     x20, x2
    mov     x21, x3
    emit    top
    mov     x0, x21
    bl      strlen
    mov     x2, x0
    mov     x1, x21                 // Preserve leading zeros in the length
    output
    emit    length_end
    mov     x1, x19
    mov     x2, x20
    mov     w0, wzr
    bl      render
    emit    raw_end
    emit    table_start
    mov     x1, x19
    mov     x2, x20
    mov     w0, #1
    bl      render
    emit    table_end
    emit    bottom
    mov     x0, x19
    mov     x8, #SYS_BRK
    svc     #0
    cmp     x0, x19
    cset    w0, ne
    b       .Lexit
.Lbad:
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
