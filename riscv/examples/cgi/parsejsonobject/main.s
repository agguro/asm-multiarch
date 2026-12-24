# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Convert a bounded CGI form into ordered JSON string pairs.
# Memory Layout:
#   Allow six bytes per input byte for the longest JSON escape, plus
#   the header, two outer string quotes and the closing object brace.
# Architecture: RISC-V 64 | Linux RV64GC LP64D little endian
# =============================================================================

    .include "linux.inc"
    .equ    SYS_BRK, 214
    .equ    MAX_BODY, 1048576
    .equ    QUOTE, 34
    .equ    BACKSLASH, 92

    .section .rodata
header:
    .ascii  "Content-type: text/html\n\n{"
header_end:
    .equ    HEADER_LEN, .-header
hex:
    .ascii  "0123456789ABCDEF"

    .section .bss
response:
    .skip   6*MAX_BODY+HEADER_LEN+3

    .section .text
    .p2align 2

# Process entry. Require POST, silently skip other methods and return 1
# for invalid input or output errors. s1 owns the break, s2 bounds the
# input. a4 advances through response. Emit nothing until parsing succeeds.
    .global _start
    .type   _start, @function
_start:
    ld      a0, 0(sp)
    addi    a1, sp, 16
    slli    a0, a0, 3
    add     a0, a0, a1
    li      a1, MAX_BODY
    li      a2, 1
    call    cgi_read_post
    li      t6, 1
    beq     a0, t6, .Lok
    bnez    a0, .Lbad
    mv      s1, a1
    add     s2, a1, a2
    lla     a4, response
    lla     a5, header
    lla     a6, header_end
    sub     a6, a6, a5
.Lheader:
    lbu     a7, 0(a5)
    addi    a5, a5, 1
    sb      a7, 0(a4)
    addi    a4, a4, 1
    addi    a6, a6, -1
    bne     a6, zero, .Lheader
    beqz    a2, .Lclose
    lla     a5, hex
    li      a6, QUOTE
    sb      a6, 0(a4)
    addi    a4, a4, 1
    mv      t1, zero                # Zero in a name, one in a value
.Lnext:
    lbu     a7, 0(a1)
    addi    a1, a1, 1
    li      t6, '&'
    beq     a7, t6, .Lseparator
    li      t6, '='
    bne     a7, t6, .Lspace
    bnez    t1, .Lemit              # Additional equals signs are literal
    li      t1, 1
    li      a7, ':'
    j       .Ldelimiter
.Lseparator:
    beqz    t1, .Linvalid
    mv      t1, zero
    li      a7, ','
.Ldelimiter:
    sb      a6, 0(a4)
    addi    a4, a4, 1
    sb      a7, 0(a4)
    addi    a4, a4, 1
    sb      a6, 0(a4)
    addi    a4, a4, 1
    j       .Lmore
.Lspace:
    li      t6, '+'
    bne     a7, t6, .Lescape
    li      a7, ' '
.Lescape:
    li      t6, QUOTE
    beq     a7, t6, .Lquote
    li      t6, BACKSLASH
    beq     a7, t6, .Lquote
    addi    t0, a7, -32
    li      t6, 94
    bgtu    t0, t6, .Lunicode
    li      t6, '<'
    beq     a7, t6, .Lunicode
    li      t6, '>'
    bne     a7, t6, .Lemit
.Lunicode:
    # Four escape bytes at an arbitrary byte offset.
    li      t0, BACKSLASH
    sb      t0, 0(a4)
    li      t0, 'u'
    sb      t0, 1(a4)
    li      t0, '0'
    sb      t0, 2(a4)
    sb      t0, 3(a4)
    addi    a4, a4, 4
    srli    t0, a7, 4
    add     t0, t0, a5
    lbu     t0, 0(t0)
    sb      t0, 0(a4)
    addi    a4, a4, 1
    andi    a7, a7, 15
    add     a7, a7, a5
    lbu     a7, 0(a7)
    j       .Lemit
.Lquote:
    li      t0, BACKSLASH
    sb      t0, 0(a4)
    addi    a4, a4, 1
.Lemit:
    sb      a7, 0(a4)
    addi    a4, a4, 1
.Lmore:
    bltu    a1, s2, .Lnext
    beqz    t1, .Linvalid
    sb      a6, 0(a4)
    addi    a4, a4, 1
.Lclose:
    li      a7, '}'
    sb      a7, 0(a4)
    addi    a4, a4, 1
    li      a0, STDOUT
    lla     a1, response
    sub     a2, a4, a1
    call    write_span
    srli    s3, a0, 63
    j       .Lrelease
.Linvalid:
    li      s3, 1
.Lrelease:
    mv      a0, s1
    li      a7, SYS_BRK
    ecall
    bne     a0, s1, .Lbad
    mv      a0, s3
    j       .Lexit
.Lok:
    mv      a0, zero
    j       .Lexit
.Lbad:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
