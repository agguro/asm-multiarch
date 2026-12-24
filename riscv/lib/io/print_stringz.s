# =============================================================================
# Project:      asm-linux-maintenance
# File:         print_stringz.s
# Description:  Send a string without its terminating zero.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2

# a0 descriptor, a1 NUL-terminated bytes readable through the final
# aligned word. Return count or negative errno after a possible prefix.
# Clobber psABI caller-saved registers. Restore ra before the tail call.
    .global print_stringz
    .type   print_stringz, @function
print_stringz:
    .cfi_startproc
    addi    sp, sp, -32
    .cfi_def_cfa_offset 32
    sd      ra, 24(sp)
    .cfi_offset ra, -8
    sd      a0, 0(sp)
    sd      a1, 8(sp)
    mv      a0, a1
    call    strlen
    mv      a2, a0
    ld      a0, 0(sp)
    ld      a1, 8(sp)
    ld      ra, 24(sp)
    .cfi_restore ra
    addi    sp, sp, 32
    .cfi_def_cfa_offset 0
    tail    write_span
    .cfi_endproc
    .size   print_stringz, .-print_stringz

    .section .note.GNU-stack,"",@progbits
