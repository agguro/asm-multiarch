# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Show both dword byte orders for a dotted IPv4 address.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"

    .section .rodata
usage:
    .ascii  "usage: ip2hex ipaddress\nwhere ipaddress is xxx.xxx.xxx.xxx\n"
usage_end:

    .section .bss
lines:
    .skip   18

    .section .text
    .p2align 2
# Print both byte orders for a single argument. Invalid input
# selects usage. Failed output alone sets the exit status to one.
    .global _start
    .type   _start, @function
_start:
    ld      a0, 0(sp)
    li      t6, 2
    bne     a0, t6, .Lusage
    ld      a0, 16(sp)
    call    IP2Hex
    bltz    a0, .Lusage             # 0xffffffff is valid
    lla     s1, lines
    call    hex_line
    call    htond
    call    hex_line
    lla     a1, lines
    li      a2, 18
    j       .Lwrite
.Lusage:
    lla     a1, usage
    lla     a2, usage_end
    sub     a2, a2, a1
.Lwrite:
    li      a0, STDOUT
    call    write_span
    srli    a0, a0, 63
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

# Private helper advances s1 by nine, preserving a0 after eight
# nibble rotations. Clobbers a1–a3.
    .type   hex_line, @function
hex_line:
    li      a1, 8
.Ldigit:
    srliw   a2, a0, 28
    slliw   a0, a0, 4
    or      a0, a0, a2
    sltiu   a3, a2, 10
    addi    a2, a2, 48
    bnez    a3, .Lstore
    addi    a2, a2, 7
.Lstore:
    sb      a2, 0(s1)
    addi    s1, s1, 1
    addi    a1, a1, -1
    bne     a1, zero, .Ldigit
    li      a2, 10
    sb      a2, 0(s1)
    addi    s1, s1, 1
    slli    a0, a0, 32
    srli    a0, a0, 32
    ret
    .size   hex_line, .-hex_line

    .section .note.GNU-stack,"",@progbits
