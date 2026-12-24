# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Demonstrate sse array addition with indexed output.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .equ    count, 4
    .equ    OFFSET, 32
    .set    kernel, sse_addarrays

    .section .rodata
    .balign 64
array_a:
    .float 1.1, 2.2, 3.3, 4.4
array_b:
    .float 10.0, 20.0, 30.0, 40.0
fmt_header:
    .asciz "SSE Results:\n"
fmt_val:
    .asciz "  [%d] = %f\n"
msg_done:
    .asciz "Done.\n"

    .include "../arrays.inc"
