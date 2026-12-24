# =============================================================================
# Project:      asm-linux-maintenance
# File:         probe.s
# Description:  Verify external data, borrowed addresses and literal printing.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .rodata
replacement:
    .asciz  "100%\n"
    .section .text
    .p2align 2
# Process entry. Mutate only this process's copy of the exported array.
# Pass zero to libc exit after all checks, one on any mismatch.
    .global _start
    .type   _start, @function
_start:
    call    getversion
    la      a1, glib_major_version
    lwu     a1, 0(a1)
    beqz    a1, .Lfail
    bne     a0, a1, .Lfail
    la      s1, versionstring1
    call    getversionstring1
    bne     a0, s1, .Lfail
    call    getversionstring2
    beqz    a0, .Lfail
    beq     a0, s1, .Lfail
    mv      s2, a0
    mv      a0, s1
    call    strlen
    mv      s3, a0
    call    printversionstring1
    bne     a0, s3, .Lfail
    mv      a0, s2
    call    strlen
    mv      s3, a0
    call    printversionstring2
    bne     a0, s3, .Lfail
    lla     a1, replacement
    mv      a0, s1
.Lcopy:
    lbu     a2, 0(a1)
    addi    a1, a1, 1
    sb      a2, 0(a0)
    addi    a0, a0, 1
    bnez    a2, .Lcopy
    call    printversionstring1
    li      t6, 5
    sub     a0, a0, t6
    snez    a0, a0
    tail    exit
.Lfail:
    li      a0, 1
    tail    exit
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
