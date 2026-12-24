# =============================================================================
# Project:      asm-linux-maintenance
# File:         page.inc
# Description:  Isolate one fixed classroom example from its editing code.
# Architecture: RISC-V 64 | RV64GC Linux process entry
# =============================================================================

    .include "linux.inc"
    .equ    SYS_MPROTECT, 226
    .equ    REGION, 65536           # Isolated aligned storage
    .equ    READ_WRITE, 3
    .equ    READ_EXEC, 5

    .section .bss
    .balign REGION
page:
    .skip   REGION

    .section .text
    .p2align 2

    .option norvc                   # All copied instructions are four bytes
    .equ    SYS_FLUSH_ICACHE, 259    # Linux RISC-V arch-specific base + 15

# Flush the edited range for all harts before fetching the fixed copy.
# A local fence.i alone would not account for task migration.
# Clobbers a0-a2 and a7. Stop on any error.
    .macro  protect mode
    lla     a0, page
    .if     \mode == READ_EXEC
    addi    a1, a0, 64
    li      a2, 0
    li      a7, SYS_FLUSH_ICACHE
    ecall
    bnez    a0, .Lfailure
    lla     a0, page
    .endif
    .ifdef  DENY
    addi    a0, a0, 1               # Test EINVAL with an unaligned base.
    .endif
    li      a1, REGION
    li      a2, \mode
    li      a7, SYS_MPROTECT
    ecall
    bnez    a0, .Lfailure
    .endm

# Finish in the original text. Optional fixed diagnostic on stdout.
    .macro  finish
    li      a0, 0
    j       .Lexit
.Lfailure:
    .ifdef  FAILURE_LEN
    li      a0, STDOUT
    lla     a1, failure
    li      a2, FAILURE_LEN
    li      a7, SYS_WRITE
    ecall
    .endif
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .endm
