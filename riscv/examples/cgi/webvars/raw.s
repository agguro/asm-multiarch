# =============================================================================
# Project:      asm-linux-maintenance
# File:         raw.s
# Description:  Test-only entry for envp records normalized by QEMU user.
# Architecture: RISC-V 64 | RV64GC Linux LP64D process entry
# =============================================================================

    .section .text
    .p2align 2

# Harness passes three argv entries, a separator and synthetic raw strings.
# Reduce argc to three. The old argv terminator now ends the new envp.
# Transfer the aligned initial stack to the unchanged program entry.
    .global raw_start
    .type   raw_start, @function
raw_start:
    ld      a0, 0(sp)
    li      t6, 4
    bltu    a0, t6, .Lmissing
    li      a0, 3
    sd      a0, 0(sp)
    sd      zero, 32(sp)            # argv[3] becomes the null separator
    j       _start
.Lmissing:
    li      a0, 2
    li      a7, 93                  # Linux exit
    ecall
    .size   raw_start, .-raw_start

    .section .note.GNU-stack,"",@progbits
