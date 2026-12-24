# =============================================================================
# Project:      asm-linux-maintenance
# File:         address.s
# Description:  Reverse octets between printed and socket address order.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .rodata
digits:
    .ascii  "0123456789ABCDEF"

    .section .text
    .p2align 2

# parse_bdaddr takes disjoint buffers a0 (six writable bytes) and a1
# (terminated XX:XX:XX:XX:XX:XX). Return a0=0 or -1 on invalid syntax.
# Earlier octets may already be written. Clobber a0-a6 and t0.
    .global parse_bdaddr
    .type   parse_bdaddr, @function
parse_bdaddr:
    li      a2, 5
.Lpair:
    li      a3, 0
    li      a4, 2
.Ldigit:
    lbu     a5, 0(a1)
    addi    a1, a1, 1
    addi    a6, a5, -48             # Subtract ASCII '0'.
    li      t0, 9
    bleu    a6, t0, .Lappend
    ori     a5, a5, 32              # Fold ASCII A..F to a..f.
    addi    a6, a5, -97
    li      t0, 5
    bgtu    a6, t0, .Lbad
    addi    a6, a6, 10
.Lappend:
    slli    a3, a3, 4
    or      a3, a3, a6
    addi    a4, a4, -1
    bnez    a4, .Ldigit
    add     t0, a0, a2
    sb      a3, 0(t0)
    lbu     a5, 0(a1)
    addi    a1, a1, 1
    beqz    a2, .Lend
    addi    a2, a2, -1
    li      t0, ':'
    beq     a5, t0, .Lpair
.Lbad:
    li      a0, -1
    ret
.Lend:
    snez    a0, a5
    neg     a0, a0
    ret
    .size   parse_bdaddr, .-parse_bdaddr

# format_bdaddr reads six bytes at a1 and writes 18 uppercase text
# bytes including NUL at disjoint a0. No result or error return.
# Clobbers a0, a2-a5 and t0. Arbitrary byte alignment.
    .global format_bdaddr
    .type   format_bdaddr, @function
format_bdaddr:
    lla     a2, digits
    li      a3, 5
.Loctet:
    add     t0, a1, a3
    lbu     a4, 0(t0)
    srli    a5, a4, 4
    andi    a4, a4, 15
    add     a5, a5, a2
    add     a4, a4, a2
    lbu     a5, 0(a5)
    lbu     a4, 0(a4)
    sb      a5, 0(a0)
    sb      a4, 1(a0)
    beqz    a3, .Lfinish
    li      a5, ':'
    sb      a5, 2(a0)
    addi    a0, a0, 3
    addi    a3, a3, -1
    j       .Loctet
.Lfinish:
    sb      zero, 2(a0)
    ret
    .size   format_bdaddr, .-format_bdaddr

    .section .note.GNU-stack,"",@progbits
