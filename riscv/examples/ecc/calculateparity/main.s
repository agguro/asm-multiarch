# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Render the sample word and report its parity.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .section .data
    .balign 4
line:
    .zero   64
    .ascii  " has parity "
result:
    .ascii  "even.\n"
line_end:
    .section .rodata
    .balign 4
odd_text:
    .ascii  "odd.\n"

    .section .text
    .p2align 2
# Linux entry, no arguments. A single buffered write reports the result.
# Exit zero when all bytes reached stdout, one on failure.
    .global _start
    .type   _start, @function
_start:
    li      a0, 0x0123456789abcdef
    .ifdef  odd
    li      t0, 1
    slli    t0, t0, 63
    xor     a0, a0, t0
    .endif
    mv      a1, a0
    lla     a2, line
    li      a3, 64
    li      a4, '0'
.Ldigit:
    srli    a5, a1, 63
    slli    a1, a1, 1
    add     a5, a4, a5
    sb      a5, 0(a2)
    addi    a2, a2, 1
    addi    a3, a3, -1
    bne     a3, zero, .Ldigit
    call    parity
    lla     a2, line_end
    lla     a1, line
    sub     a2, a2, a1
    beqz    a0, .Lwrite
    lla     a3, odd_text
    lla     a4, result
    lw      a5, 0(a3)
    sw      a5, 0(a4)
    lbu     a5, 4(a3)
    sb      a5, 4(a4)
    addi    a2, a2, -1
.Lwrite:
    li      a0, STDOUT
    call    write_span
    srli    a0, a0, 63
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
