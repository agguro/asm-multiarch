# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Convert a synthetic CGI form to a local VAT fixture request.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .rodata
prefix:
    .ascii  "countrycode=XX&number="
prefix_end:
    .equ    prefix_len, 22
reply:
    .ascii  "Content-Type: application/json\r\n\r\n"
reply_end:

# Read exactly the form layout posted by the example. Only the reserved
# fixture country XX is accepted. Copy ten checked digits into the path.
    .macro  prepare
    addi    a0, sp, 32              # Two arguments and their sentinel
    li      a1, (prefix_len+10)
    li      a2, 1
    call    cgi_read_post
    bnez    a0, .Lfailure
    li      t6, (prefix_len+10)
    bne     a2, t6, .Lfailure
    mv      s1, a1
    lla     a3, prefix
    lla     a4, prefix_end
    sub     a4, a4, a3
.Lprefix:
    lbu     a5, 0(a1)
    addi    a1, a1, 1
    lbu     a6, 0(a3)
    addi    a3, a3, 1
    bne     a5, a6, .Lfailure
    addi    a4, a4, -1
    bne     a4, zero, .Lprefix
    lla     a3, number
    li      a4, 10
.Ldigit:
    lbu     a5, 0(a1)
    addi    a1, a1, 1
    addi    a6, a5, -'0'
    li      t6, 9
    bgtu    a6, t6, .Lfailure
    sb      a5, 0(a3)
    addi    a3, a3, 1
    addi    a4, a4, -1
    bne     a4, zero, .Ldigit
    mv      a0, s1                  # Release POST storage before GET
    li      a7, SYS_BRK
    ecall
    bne     a0, s1, .Lfailure
    .endm

# Search s3 received bytes for CRLF CRLF without reading beyond
# the response. Accumulate one byte at a time for any alignment.
    .macro  emit
    mv      s4, s2
    li      t0, 0x0d0a0d0a
    li      t1, 0
.Lscan:
    beqz    s3, .Lfailure
    lbu     t2, 0(s4)
    slliw   t1, t1, 8
    or      t1, t1, t2
    addi    s4, s4, 1
    addi    s3, s3, -1
    bne     t1, t0, .Lscan
.Lbody:
    li      a0, STDOUT
    lla     a1, reply
    lla     a2, reply_end
    sub     a2, a2, a1
    call    write_span
    bltz    a0, .Lfailure
    li      a0, STDOUT
    mv      a1, s4
    mv      a2, s3
    call    write_span
    bltz    a0, .Lfailure
    .endm
    .include "../vat_get.inc"
