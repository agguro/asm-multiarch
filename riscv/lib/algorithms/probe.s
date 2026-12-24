# =============================================================================
# Project:      asm-linux-maintenance
# File:         probe.s
# Description:  Read guarded Sudoku boards from a regular fixture file.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .equ    INPUT, 83*4             # Two canaries around 81 cells
    .equ    OUTPUT, INPUT+4         # Prepend the status word
    .section .bss
    .balign 4
record:
    .skip   OUTPUT

    .section .text
    .p2align 2

# Exit zero at EOF or one for a partial record or output failure.
# Keep the address in s0 across library calls.
    .global _start
    .type   _start, @function
_start:
    lla     s0, record
.Lread:
    li      a0, STDIN
    addi    a1, s0, 4
    li      a2, INPUT
    li      a7, SYS_READ
    ecall
    beqz    a0, .Lexit
    li      t0, INPUT
    bne     a0, t0, .Lerror
    addi    a0, s0, 8
    call    solve_sudoku
    sw      a0, 0(s0)
    li      a0, STDOUT
    mv      a1, s0
    li      a2, OUTPUT
    call    write_span
    li      t0, OUTPUT
    beq     a0, t0, .Lread
.Lerror:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
