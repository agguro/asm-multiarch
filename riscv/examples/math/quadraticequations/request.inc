# =============================================================================
# Project:      asm-linux-maintenance
# File:         request.inc
# Description:  CGI environment lookup, exact-length POST reads and form fields.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .equ    SYS_BRK, 214
    .equ    body_limit, 4096

    .section .bss
    .balign 8
fields:
d:
    .skip   8
root1:
    .skip   8
root2:
    .skip   8

    .section .text

    .p2align 2
# read_form takes envp in a0 and fills three signed fields. Non-POST
# exits silently, malformed input exits 1. Clobber volatile registers.
    .type   read_form, @function
read_form:
    addi    sp, sp, -16
    sd      ra, 8(sp)
    li      a1, body_limit
    li      a2, 1
    call    cgi_read_post
    li      t6, 1
    beq     a0, t6, .Lok
    bnez    a0, .Lbad
    beqz    a2, .Lbad
    mv      t0, a1
    add     t1, a1, a2
    li      a3, '&'
    sb      a3, 0(t1)
    sb      zero, 1(t1)
    sb      zero, 2(t1)
    sb      zero, 3(t1)               # Reader provides four extra bytes
    mv      t2, zero                # Seen-field bit mask
    li      t3, 10
.Lkey:
    lbu     a3, 0(a1)
    addi    a1, a1, 1
    mv      a4, zero
    li      t6, 'd'
    beq     a3, t6, .Lkey_end
    li      t6, 'x'
    bne     a3, t6, .Lbad
    lbu     a4, 0(a1)
    addi    a1, a1, 1
    addi    a4, a4, -'0'
    li      t6, 1
    beq     a4, t6, .Lkey_end
    li      t6, 2
    bne     a4, t6, .Lbad
.Lkey_end:
    lbu     a3, 0(a1)
    addi    a1, a1, 1
    li      t6, '='
    bne     a3, t6, .Lbad
    li      a3, 1
    sll     a3, a3, a4
    and     t5, t2, a3
    bne     t5, zero, .Lbad
    or      t2, t2, a3
    lbu     a3, 0(a1)
    li      t6, '-'
    sub     a5, a3, t6
    seqz    a5, a5
    bne     a3, t6, .Lpositive
    addi    a1, a1, 1
    j       .Ldigits
.Lpositive:
    li      t6, '%'
    bne     a3, t6, .Ldigits
    lbu     a3, 1(a1)
    li      t6, '2'
    bne     a3, t6, .Lbad
    lbu     a3, 2(a1)
    ori     a3, a3, 32
    li      t6, 'b'
    bne     a3, t6, .Lbad
    addi    a1, a1, 3
.Ldigits:
    mv      a2, zero
.Ldigit:
# Negative accumulation accommodates the full INT64_MIN magnitude.
    lbu     a3, 0(a1)
    addi    a1, a1, 1
    addi    a3, a3, -'0'
    li      t6, 9
    bgtu    a3, t6, .Lbad
    mulh    a6, a2, t3
    mul     a2, a2, t3
    srai    t6, a2, 63
    bne     a6, t6, .Lbad
    sub     a2, a2, a3
    bgtz    a2, .Lbad
    lbu     a3, 0(a1)
    li      t6, '&'
    bne     a3, t6, .Ldigit
    bnez    a5, .Lstore
    neg     a2, a2
    bltz    a2, .Lbad
.Lstore:
    lla     a3, fields
    slli    a4, a4, 3
    add     a3, a3, a4
    sd      a2, 0(a3)
    addi    a1, a1, 1
    bltu    a1, t1, .Lkey
    beq     a1, t1, .Lbad           # Reject trailing ampersand
    li      t6, 7
    bne     t2, t6, .Lbad
    mv      a0, t0
    li      a7, SYS_BRK
    ecall
    bne     a0, t0, .Lbad
    ld      ra, 8(sp)
    addi    sp, sp, 16
    ret
    .size   read_form, .-read_form
