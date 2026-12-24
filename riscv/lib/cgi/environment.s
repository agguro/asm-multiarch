# =============================================================================
# Project:      asm-linux-maintenance
# File:         environment.s
# Description:  Find the first matching CGI key without modifying envp.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2

# cgi_lookup takes a null-terminated pointer vector in a0, a key including
# '=' in a1, and its nonzero byte count in a2. Return a borrowed value
# pointer in a0 or null if absent. Clobbers a0, a3-a7.
    .global cgi_lookup
    .type   cgi_lookup, @function
cgi_lookup:
    mv      a3, a0
.Lnext:
    ld      a0, 0(a3)
    addi    a3, a3, 8
    beqz    a0, .Ldone
    mv      a4, a1
    mv      a5, a2
.Lcompare:
    lbu     a6, 0(a0)
    addi    a0, a0, 1
    beqz    a6, .Lnext              # Short environment string
    lbu     a7, 0(a4)
    addi    a4, a4, 1
    bne     a6, a7, .Lnext
    addi    a5, a5, -1
    bnez    a5, .Lcompare
.Ldone:
    ret
    .size   cgi_lookup, .-cgi_lookup

    .section .note.GNU-stack,"",@progbits
