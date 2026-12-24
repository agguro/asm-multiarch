# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Show the declared POST length, encoded form and field table.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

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
top_stop:
length_end:
    .ascii  "</b></i> bytes.</span><br /><span>parameters stripped from HTTP header: <i><b>"
length_end_stop:
raw_end:
    .ascii  "</b></i></span><br /><br />"
raw_end_stop:

    .section .text
    .p2align 2

# Process entry. Keep body, byte count and original decimal length in
# s1-s3 across writes. Exit 1 for invalid input, allocation or I/O errors.
# The process exclusively owns brk. On output failure process exit frees it.
    .global _start
    .type   _start, @function
_start:
    ld      a0, 0(sp)
    addi    a1, sp, 16
    slli    a0, a0, 3
    add     a0, a0, a1
    li      a1, MAX_BODY
    mv      a2, zero                # CONTENT_LENGTH alone suffices at the CLI
    call    cgi_read_post
    bnez    a0, .Lbad
    mv      s1, a1
    mv      s2, a2
    mv      s3, a3
    emit    top
    mv      a0, s3
    call    strlen
    mv      a2, a0
    mv      a1, s3                  # Preserve leading zeros in the length
    output
    emit    length_end
    mv      a1, s1
    mv      a2, s2
    mv      a0, zero
    call    render
    emit    raw_end
    emit    table_start
    mv      a1, s1
    mv      a2, s2
    li      a0, 1
    call    render
    emit    table_end
    emit    bottom
    mv      a0, s1
    li      a7, SYS_BRK
    ecall
    sub     a0, a0, s1
    snez    a0, a0
    j       .Lexit
.Lbad:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
