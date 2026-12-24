# =============================================================================
# Project:      asm-linux-maintenance
# File:         dump.inc
# Description:  Render character references and hex in two passes over a body.
# Memory Layout:
#   Each byte needs six character-panel bytes and three hex-panel bytes.
#   Each full row adds a six-byte break in each panel.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .equ    SYS_BRK, 214
    .section .rodata
top:
    .ascii  "Content-type: text/html\n\n<!DOCTYPE html><html><head>"
    .ascii  "<title>Show RAW POST DATA</title></head><body>"
    .ascii  "<pre><div id=\"chars\" style=\"float:left;margin-right:100px;\">"
top_end:
    .equ    top_len, .-top
middle:
    .ascii  "</div><div id=\"hex\" style=\"float:left; border-left: 1px solid #ccc;padding-left: 10px;\">"
middle_end:
    .equ    middle_len, .-middle
bottom:
    .ascii  "</div></pre></body></html>"
bottom_end:
    .equ    bottom_len, .-bottom
    .section .bss
response:
    .skip   top_len+middle_len+bottom_len+9*MAX_BODY+12*(MAX_BODY/COLUMNS)

    .macro  append label
    lla     a1, \label
    lla     a2, \label\()_end
    sub     a2, a2, a1
.Lcopy\@:
    lbu     a3, 0(a1)
    addi    a1, a1, 1
    sb      a3, 0(a0)
    addi    a0, a0, 1
    addi    a2, a2, -1
    bne     a2, zero, .Lcopy\@
    .endm

    .section .text
    .p2align 2

# Process entry. Skip argv and its terminator before locating envp.
# s1 holds the original break, s2 the input length. Other methods
# exit silently. Malformed requests and write failures exit 1.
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
    li      t6, 2
    beq     a0, t6, .Llimited
    bnez    a0, .Lbad
    mv      s1, a1
    mv      s2, a2
    lla     a0, response
    append  top
    li      a4, 0
    call    .Lconvert
    append  middle
    li      a4, 1
    call    .Lconvert
    append  bottom
    lla     a1, response
    sub     a2, a0, a1
    mv      a0, s1
    li      a7, SYS_BRK
    ecall
    bne     a0, s1, .Lbad
    j       .Lwrite
.Llimited:
    lla     a1, limited
    lla     a2, limited_end
    sub     a2, a2, a1
.Lwrite:
    li      a0, STDOUT
    call    write_span
    bltz    a0, .Lbad
.Lok:
    li      a0, 0
    j       .Lexit
.Lbad:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

# Private panel conversion. a0 advances through response, s1 and s2
# give input and length. a4 selects characters (0) or hex (1).
# Clobbers a1-a3, a5-a7 and t0-t2. No allocation or failure path.
    .type   .Lconvert, @function
.Lconvert:
    mv      a1, s1
    mv      a2, s2
    beqz    a2, .Ldone
    li      a3, COLUMNS
.Lbyte:
    lbu     a5, 0(a1)
    addi    a1, a1, 1
    bnez    a4, .Lhex
    addi    a6, a5, -32             # Keep printable ASCII 32..126.
    li      a7, 94
    bleu    a6, a7, .Lentity
    li      a5, '.'
.Lentity:
    li      a6, '&'
    sb      a6, 0(a0)
    li      a6, 35                  # ASCII number sign
    sb      a6, 1(a0)
    li      a6, 'x'
    sb      a6, 2(a0)
    addi    a0, a0, 3
    j       .Ldigits
.Lhex:
    li      a6, ' '
    sb      a6, 0(a0)
    addi    a0, a0, 1
.Ldigits:
    .ifdef  SEPARATE_NIBBLES
    andi    a6, a5, 15
    srli    a7, a5, 4
    .irp    digit, a6, a7
    sltiu   t0, \digit, 10
    addi    t0, t0, -1
    andi    t0, t0, 7
    add     \digit, \digit, t0
    addi    \digit, \digit, '0'
    .endr
    .else
    # The smaller viewer biases two byte lanes at once. Neither
    # correction can carry into its neighbour.
    andi    a6, a5, 15
    srli    a7, a5, 4
    slli    a7, a7, 8
    or      a6, a6, a7
    li      t0, 0x3030
    or      a6, a6, t0
    andi    a7, a6, 255
    li      t0, '9'
    bleu    a7, t0, .Lhigh
    addi    a6, a6, 7
.Lhigh:
    srli    a7, a6, 8
    bleu    a7, t0, .Lstore
    addi    a6, a6, 0x700
    srli    a7, a6, 8
    .endif
.Lstore:
    sb      a7, 0(a0)
    sb      a6, 1(a0)
    addi    a0, a0, 2
    bnez    a4, .Lrow
    li      a6, 59
    sb      a6, 0(a0)
    addi    a0, a0, 1
.Lrow:
    addi    a3, a3, -1
    bnez    a3, .Lnext
    lla     t0, .Lbreak
    .irp    i, 0, 1, 2, 3, 4, 5
    lbu     t1, \i(t0)
    sb      t1, \i(a0)
    .endr
    addi    a0, a0, 6
    li      a3, COLUMNS
.Lnext:
    addi    a2, a2, -1
    bnez    a2, .Lbyte
.Ldone:
    ret
    .size   .Lconvert, .-.Lconvert

    .section .rodata
.Lbreak:
    .ascii  "<br />"

    .section .note.GNU-stack,"",@progbits
