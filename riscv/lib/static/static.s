# =============================================================================
# Project:      asm-linux-maintenance
# File:         static.s
# Source:       nasm-archive/examples/libraries/static/static.asm
# Description:  Write a fixed greeting with one Linux syscall.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .section .rodata
message:
    .ascii  "hello, you are in the static library\n"
message_end:

    .section .text
    .p2align 2
# writestring takes no arguments. Return the raw stdout write result
# in a0 including short counts or negative errno. Clobber a0-a2 and a7.
    .global writestring
    .type   writestring, @function
writestring:
    li      a0, STDOUT
    lla     a1, message
    lla     a2, message_end
    sub     a2, a2, a1
    li      a7, SYS_WRITE
    ecall
    ret
    .size   writestring, .-writestring

    .section .note.GNU-stack,"",@progbits
