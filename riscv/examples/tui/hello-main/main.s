# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Return a checked greeting status through a psABI frame.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .rodata
    .macro  greeting
message:
    .ascii  "Hello world from main\n"
    .equ    LENGTH, .-message
    .endm
    greeting

    .section .text
    .p2align 2

# Ignore argc, argv and envp. Preserve s0 and the caller return address
# across print. Return zero on success or one on failure. Volatiles change.
    .global main
    .type   main, @function
main:
    .cfi_startproc
    addi    sp, sp, -16
    .cfi_def_cfa_offset 16
    sd      ra, 8(sp)
    .cfi_offset ra, -8
    sd      s0, 0(sp)
    .cfi_offset s0, -16
    addi    s0, sp, 16
    lla     a0, message
    li      a1, LENGTH
    call    print
    sltz    a0, a0
    ld      s0, 0(sp)
    .cfi_restore s0
    ld      ra, 8(sp)
    .cfi_restore ra
    addi    sp, sp, 16
    .cfi_def_cfa_offset 0
    ret
    .cfi_endproc
    .size   main, .-main

    .section .note.GNU-stack,"",@progbits
