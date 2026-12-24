# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Based on the CasseroleBoi example credited in the subtree.
# Description:  Return from a fixed greeting through an explicit continuation.
# Architecture: RISC-V 64 | RV64GC Linux process entry
# =============================================================================

    .include "page.inc"
    .section .rodata
success:
    .ascii  "mprotect output value 0.\n"
    .equ    SUCCESS_LEN, .-success
failure:
    .ascii  "mprotect failure.\n"
    .equ    FAILURE_LEN, .-failure
message:
    .ascii  "copied code executed!\n"
    .equ    MESSAGE_LEN, .-message

    .section .text
    .p2align 2

# No inputs. Write the status and greeting on success. Use s1 as
# the continuation instead of ra. Exit one on a protection failure.
    .global _start
    .type   _start, @function
_start:
    lla     s2, page
    lla     a3, .Lgreeting
    ld      a4, 0(a3)
    ld      a5, 8(a3)
    sd      a4, 0(s2)
    sd      a5, 8(s2)
    protect READ_EXEC
    li      a0, STDOUT
    lla     a1, success
    li      a2, SUCCESS_LEN
    li      a7, SYS_WRITE
    ecall
    lla     s1, .Lback
    lla     a1, message             # Resolve before changing PC.
    li      a0, STDOUT
    jr      s2
.Lback:
    finish
    .balign 8
.Lgreeting:
    li      a2, MESSAGE_LEN
    li      a7, SYS_WRITE
    ecall
    jr      s1
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
