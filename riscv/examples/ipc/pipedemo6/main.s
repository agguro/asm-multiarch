# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Select an acknowledged byte stream or a command pipeline.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "../pipe.inc"
    .ifdef  pipeline
    .include "pipeline.inc"
    .else
    .include "archive.inc"
    .endif

.Lpipe_error:
    li      a0, 2
    send    pipe_error
    j       .Lbad
.Lfork_error:
    li      a0, 2
    send    fork_error
.Lbad:
    li      a0, 1
    j       .Lexit
.Lok:
    mv      a0, zero
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
