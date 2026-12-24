// =============================================================================
// Project:      asm-linux-maintenance
// File:         table.inc
// Description:  Render encoded GET and POST fields in the archive's HTML table.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .rodata
table_start:
    .ascii  "<table align=\"left\" width=\"25%\" border=\"0\" cellpadding=\"0\" cellspacing=\"0\" class=\"params\">"
    .ascii  "<tr><td><b><u>name</u></b></td><td><b><u>value</u></b></td></tr><tr><td class=\"name\">"
    .equ    table_start_len, .-table_start
column:
    .ascii  "</td><td class=\"value\">"
    .equ    column_len, .-column
row:
    .ascii  "</td></tr><tr><td class=\"name\">"
    .equ    row_len, .-row
table_end:
    .ascii  "</td></tr></table>"
    .equ    table_end_len, .-table_end
bottom:
    .ascii  "</pre></body></html>"
    .equ    bottom_len, .-bottom
less:
    .ascii  "&lt;"
    .equ    less_len, .-less
greater:
    .ascii  "&gt;"
    .equ    greater_len, .-greater
amp:
    .ascii  "&amp;"
    .equ    amp_len, .-amp

    .macro  output
    mov     x0, #STDOUT
    bl      write_span
    tbnz    x0, #63, .Lbad
    .endm

    .macro  emit label
    adr     x1, \label
    mov     x2, #\label\()_len
    output
    .endm

    .section .text
    .p2align 2

// Private render takes x1 bytes, x2 length, w0=0 for text or 1 for form
// fields. Escape HTML and write to stdout. Return normally on success.
// On failure the enclosing process exits via .Lbad. Volatile registers
// and NZCV may change. State 2 means the value column has begun.
    .type   render, %function
render:
    stp     x19, x20, [sp, #-32]!
    stp     x21, x30, [sp, #16]
    mov     w19, w0
    mov     x20, x1
    add     x21, x1, x2
.Lscan:
    cmp     x20, x21
    b.eq    .Ldone
    ldrb    w3, [x20], #1
    cmp     w3, #'<'
    b.eq    .Lless
    cmp     w3, #'>'
    b.eq    .Lgreater
    cmp     w3, #'&'
    b.eq    .Lamp
    cmp     w3, #'='
    b.ne    .Lcopy
    cmp     w19, #1                 // Only split at the first equals sign
    b.ne    .Lcopy
    mov     w19, #2
    emit    column
    b       .Lscan
.Lamp:
    cbz     w19, .Ltext_amp
    mov     w19, #1
    emit    row
    b       .Lscan
.Ltext_amp:
    emit    amp
    b       .Lscan
.Lless:
    emit    less
    b       .Lscan
.Lgreater:
    emit    greater
    b       .Lscan
.Lcopy:
    sub     x1, x20, #1
    mov     x2, #1
    output
    b       .Lscan
.Ldone:
    ldp     x21, x30, [sp, #16]
    ldp     x19, x20, [sp], #32
    ret
    .size   render, .-render
