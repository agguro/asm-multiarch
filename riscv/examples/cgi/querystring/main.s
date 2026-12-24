# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Read QUERY_STRING from the CGI environment and display fields.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .include "../table.inc"

    .section .rodata
key:
    .ascii  "QUERY_STRING="
key_stop:
top:
    .ascii  "Content-type: text/html\n\n"
    .ascii  "<!DOCTYPE html><html><head><title>CGI : Get URL parameters</title></head>"
    .ascii  "<body><pre><h1>Get URL parameters</h1>"
top_stop:
empty:
    .ascii  "<b>no url parameters</b>"
empty_stop:

    .section .text
    .p2align 2

# Process entry, synthetic environment only. Preserve the query in s1
# and byte count in s2 across writes. Exit 1 for returned write errors.
    .global _start
    .type   _start, @function
_start:
    emit    top
    ld      a0, 0(sp)
    addi    a1, sp, 16
    slli    a0, a0, 3
    add     a0, a0, a1
    lla     a1, key
    lla     a2, key_stop
    sub     a2, a2, a1
    call    cgi_lookup
    beqz    a0, .Lbottom            # Missing differs from present but empty
    mv      s1, a0
.Lcount:
    lbu     a1, 0(a0)
    addi    a0, a0, 1
    bnez    a1, .Lcount
    addi    a0, a0, -1
    sub     s2, a0, s1
    beq     s2, zero, .Lempty
    emit    table_start
    mv      a1, s1
    mv      a2, s2
    li      a0, 1
    call    render
    emit    table_end
    j       .Lbottom
.Lempty:
    emit    empty
.Lbottom:
    emit    bottom
    mv      a0, zero
    j       .Lexit
.Lbad:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
