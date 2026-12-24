# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Pack sixteen decimal nines before printing the hint.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .section .rodata
    .balign 8
sample:
    .quad   9999999999999999
message:
    .ascii  "This program must be viewed in a debugger.\n"
message_end:

    .section .text
    .p2align 2

# Process entry, no arguments. At inspect_result a0 holds the packed result.
# Print only the archive prompt. Exit 1 on output error, otherwise 0.
    .global _start
    .type   _start, @function
_start:
    lla     a0, sample
    ld      a0, 0(a0)
    call    Bin2bcd
inspect_result:
    li      a0, STDOUT
    lla     a1, message
    lla     a2, message_end
    sub     a2, a2, a1
    call    write_span
    srli    a0, a0, 63
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
