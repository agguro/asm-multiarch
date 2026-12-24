# =============================================================================
# Project:      asm-linux-maintenance
# File:         cwd.inc
# Description:  Acquire a getcwd buffer from a privately owned process break.
# Architecture: RISC-V 64 | RV64GC Linux LP64D
# =============================================================================

    .equ    SYS_BRK, 214
    .equ    SYS_GETCWD, 17
    .equ    ERANGE, 34

# Supply a positive immediate step and two local failure labels.
# Return a0 byte count including NUL and s1 original break and path.
# Clobbers a0, a1, a7, s1, s2 and t6. Release on every path.
    .macro  cwd_acquire step, memory_error, path_error
    mv      a0, zero
    li      a7, SYS_BRK
    ecall
    mv      s1, a0
    mv      s2, a0
.Lgrow\@:
    mv      t6, s2
    addi    s2, s2, \step
    bltu    s2, t6, \memory_error
    mv      a0, s2
    li      a7, SYS_BRK
    ecall
    bne     a0, s2, \memory_error
    mv      a0, s1
    sub     a1, s2, s1
    li      a7, SYS_GETCWD
    ecall
    li      t6, -ERANGE
    beq     a0, t6, .Lgrow\@
    bltz    a0, \path_error
    .endm

# Restore s1 as the program break. Set exit status s3 to one on failure.
# Clobber a0, and a7. The acquired path becomes invalid.
    .macro  cwd_release
    mv      a0, s1
    li      a7, SYS_BRK
    ecall
    beq     a0, s1, .Lreleased\@
    li      s3, 1
.Lreleased\@:
    .endm
