// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Read QUERY_STRING from the CGI environment and display fields.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .include "../table.inc"

    .section .rodata
key:
    .ascii  "QUERY_STRING="
    .equ    key_len, .-key
top:
    .ascii  "Content-type: text/html\n\n"
    .ascii  "<!DOCTYPE html><html><head><title>CGI : Get URL parameters</title></head>"
    .ascii  "<body><pre><h1>Get URL parameters</h1>"
    .equ    top_len, .-top
empty:
    .ascii  "<b>no url parameters</b>"
    .equ    empty_len, .-empty

    .section .text
    .p2align 2

// Process entry, synthetic environment only. Preserve the query in x19
// and byte count in x20 across writes. Exit 1 for returned write errors.
    .global _start
    .type   _start, %function
_start:
    emit    top
    ldr     x0, [sp]
    add     x1, sp, #16
    add     x0, x1, x0, lsl #3
    adr     x1, key
    mov     x2, #key_len
    bl      cgi_lookup
    cbz     x0, .Lbottom            // Missing differs from present but empty
    mov     x19, x0
.Lcount:
    ldrb    w1, [x0], #1
    cbnz    w1, .Lcount
    sub     x0, x0, #1
    subs    x20, x0, x19
    b.eq    .Lempty
    emit    table_start
    mov     x1, x19
    mov     x2, x20
    mov     w0, #1
    bl      render
    emit    table_end
    b       .Lbottom
.Lempty:
    emit    empty
.Lbottom:
    emit    bottom
    mov     w0, wzr
    b       .Lexit
.Lbad:
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
