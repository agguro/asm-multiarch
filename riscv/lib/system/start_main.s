# =============================================================================
# Project:      asm-linux-maintenance
# File:         start_main.s
# Description:  Pass Linux initial stack vectors to an assembly main.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .section .text
    .p2align 2

# Linux supplies a 16-byte aligned stack. Pass argc in a0, argv in a1,
# envp in a2. Terminate via SYS_EXIT with main's result. No CRT cleanup.
    .global _start
    .type   _start, @function
_start:
    .cfi_startproc
    .cfi_undefined ra
    li      s0, 0                   # End of the optional frame chain
    ld      a0, 0(sp)
    addi    a1, sp, 8
    slli    a2, a0, 3
    add     a2, a1, a2
    addi    a2, a2, 8               # Skip the null argv sentinel.
    call    main
    li      a7, SYS_EXIT
    ecall
    .cfi_endproc
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
