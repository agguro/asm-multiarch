# =============================================================================
# Project:      asm-linux-maintenance
# File:         screen.inc
# Description:  Fill text memory and display a greeting.
# Architecture: x86-64 | AT&T Syntax
# =============================================================================

# Fill 80 by 25 text cells in RDI with white-on-blue spaces, then replace
# the first twelve cells with "Hello World!". DF clear, destroys RAX/RCX/RDI.
    movl    $500, %ecx
    movabsq $0x1f201f201f201f20, %rax
    rep stosq
    subq    $4000, %rdi
    movabsq $0x1f6c1f6c1f651f48, %rax
    stosq
    movabsq $0x1f6f1f571f201f6f, %rax
    stosq
    movabsq $0x1f211f641f6c1f72, %rax
    stosq
