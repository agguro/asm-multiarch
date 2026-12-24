# =============================================================================
# Project:      asm-linux-maintenance
# File:         hello.s
# Source:       x86_64/examples/tui/basics/static-library/hello.asm
# Description:  Resolve two callable assembly symbols from a static archive.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .section .rodata
message:
    .ascii  "Hello world!\n"
message_end:
    .section .text
    .p2align 2

# Process entry. Exit from the archive always succeeds, so handle
# a failed or short write with a separate status-one syscall.
    .global _start
    .type   _start, @function
_start:
    lla     a0, message
    lla     a1, message_end
    sub     a1, a1, a0
    mv      s1, a1
    call    WriteString
    beq     a0, s1, Exit
    li      a0, 1
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
