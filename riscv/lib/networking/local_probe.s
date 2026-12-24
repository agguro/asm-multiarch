# =============================================================================
# Project:      asm-linux-maintenance
# File:         local_probe.s
# Description:  Probe address guards or a single disposable loopback stream.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .include "networking/socket.inc"
    .section .data
    .balign 8
result:
    .quad   0
    .fill   18, 1, '!'
    .section .bss
payload:
    .skip   2048

    .section .text
    .p2align 2
# A single port argument requests address bytes only. An additional
# argument selects the transfer and local write-shutdown test.
    .global _start
    .type   _start, @function
_start:
    ld      t0, 0(sp)
    li      t6, 2
    bltu    t0, t6, .Lbad
    ld      a0, 16(sp)
    bgtu    t0, t6, .Ltransfer
    lla     s1, result
    addi    a1, s1, 9
    call    local_address
    sd      a0, 0(s1)
    li      a0, STDOUT
    mv      a1, s1
    li      a2, 26
    call    write_span
    li      t6, 26
    beq     a0, t6, .Lok
    j       .Lbad
.Ltransfer:
    call    local_connect
    bltz    a0, .Lbad
    mv      s1, a0
    lla     s2, payload
    li      a2, 0
.Lfill:
    add     t0, s2, a2
    sb      a2, 0(t0)
    addi    a2, a2, 1
    li      t6, 2048
    bltu    a2, t6, .Lfill
    mv      a1, s2
    li      a2, 0
    call    send_request
    bnez    a0, .Lbad
    mv      a0, s1
    mv      a1, s2
    li      a2, 2048
    call    send_request
    bnez    a0, .Lbad
    mv      a0, s1
    li      a1, SHUT_WR
    li      a7, SYS_SHUTDOWN
    ecall
    bnez    a0, .Lbad
    mv      a0, s1
    mv      a1, s2
    li      a2, 1
    call    send_request
    li      t6, -32
    bne     a0, t6, .Lbad
.Lok:
    li      a0, 0
    j       .Lexit
.Lbad:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
