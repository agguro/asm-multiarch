# =============================================================================
# Project:      asm-linux-maintenance
# File:         table.inc
# Description:  Render encoded GET and POST fields in the archive's HTML table.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .rodata
table_start:
    .ascii  "<table align=\"left\" width=\"25%\" border=\"0\" cellpadding=\"0\" cellspacing=\"0\" class=\"params\">"
    .ascii  "<tr><td><b><u>name</u></b></td><td><b><u>value</u></b></td></tr><tr><td class=\"name\">"
table_start_stop:
column:
    .ascii  "</td><td class=\"value\">"
column_stop:
row:
    .ascii  "</td></tr><tr><td class=\"name\">"
row_stop:
table_end:
    .ascii  "</td></tr></table>"
table_end_stop:
bottom:
    .ascii  "</pre></body></html>"
bottom_stop:
less:
    .ascii  "&lt;"
less_stop:
greater:
    .ascii  "&gt;"
greater_stop:
amp:
    .ascii  "&amp;"
amp_stop:

    .macro  output
    li      a0, STDOUT
    call    write_span
    bltz    a0, .Lbad
    .endm

    .macro  emit label
    lla     a1, \label
    lla     a2, \label\()_stop
    sub     a2, a2, a1
    output
    .endm

    .section .text
    .p2align 2

# Private render takes a1 bytes, a2 length, a0=0 for text or 1 for form
# fields. Escape HTML and write to stdout. Return normally on success.
# On failure the enclosing process exits via .Lbad. Volatile registers
# may change. State 2 means the value column has begun.
    .type   render, @function
render:
    addi    sp, sp, -32
    sd      s1, 0(sp)
    sd      s2, 8(sp)
    sd      s3, 16(sp)
    sd      ra, 24(sp)
    mv      s1, a0
    mv      s2, a1
    add     s3, a1, a2
.Lscan:
    beq     s2, s3, .Ldone
    lbu     a3, 0(s2)
    addi    s2, s2, 1
    li      t6, '<'
    beq     a3, t6, .Lless
    li      t6, '>'
    beq     a3, t6, .Lgreater
    li      t6, '&'
    beq     a3, t6, .Lamp
    li      t6, '='
    bne     a3, t6, .Lcopy
    li      t6, 1
    bne     s1, t6, .Lcopy
    li      s1, 2
    emit    column
    j       .Lscan
.Lamp:
    beqz    s1, .Ltext_amp
    li      s1, 1
    emit    row
    j       .Lscan
.Ltext_amp:
    emit    amp
    j       .Lscan
.Lless:
    emit    less
    j       .Lscan
.Lgreater:
    emit    greater
    j       .Lscan
.Lcopy:
    addi    a1, s2, -1
    li      a2, 1
    output
    j       .Lscan
.Ldone:
    ld      ra, 24(sp)
    ld      s3, 16(sp)
    ld      s2, 8(sp)
    ld      s1, 0(sp)
    addi    sp, sp, 32
    ret
    .size   render, .-render
