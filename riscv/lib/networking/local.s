# =============================================================================
# Project:      asm-linux-maintenance
# File:         local.s
# Description:  IPv4 stream helpers restricted to the loopback address.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .include "linux/file.inc"
    .include "networking/socket.inc"
    .section .text
    .p2align 2
# local_address takes a NUL-terminated port at a0 and 16 writable
# bytes at a1. Return zero or -EINVAL, leaving output intact on error.
# All helpers may change volatile integer registers.
    .global local_address
    .type   local_address, @function
local_address:
    li      a2, 0
    li      a3, 5
    li      a4, 10
.Ldigit:
    lbu     a5, 0(a0)
    addi    a0, a0, 1
    beqz    a5, .Lport
    beqz    a3, .Lbad
    addi    a5, a5, -'0'
    li      t6, 9
    bgtu    a5, t6, .Lbad
    mul     a2, a2, a4
    add     a2, a2, a5
    addi    a3, a3, -1
    j       .Ldigit
.Lport:
    li      t6, 1024
    bltu    a2, t6, .Lbad
    srli    a3, a2, 16
    bnez    a3, .Lbad
    li      a3, AF_INET
    sb      a3, 0(a1)
    sb      zero, 1(a1)
    srli    a3, a2, 8
    sb      a3, 2(a1)
    sb      a2, 3(a1)
    li      a3, 127
    sb      a3, 4(a1)
    sb      zero, 5(a1)
    sb      zero, 6(a1)
    li      a3, 1
    sb      a3, 7(a1)
    .irp    i, 8,9,10,11,12,13,14,15
    sb      zero, \i(a1)
    .endr
    li      a0, 0
    ret
.Lbad:
    li      a0, -22
    ret
    .size   local_address, .-local_address

# local_connect takes the port string in a0. Return an owned socket
# in a0, closing it on failure while retaining the negative errno.
    .global local_connect
    .type   local_connect, @function
local_connect:
    addi    sp, sp, -32
    sd      s1, 0(sp)
    sd      ra, 8(sp)
    addi    a1, sp, 16
    call    local_address
    bnez    a0, .Lreturn
    li      a0, AF_INET
    li      a1, SOCK_STREAM
    li      a2, 0
    li      a7, SYS_SOCKET
    ecall
    bltz    a0, .Lreturn
    mv      s1, a0
    addi    a1, sp, 16
    li      a2, SIN_SIZE
    li      a7, SYS_CONNECT
    ecall
    beqz    a0, .Lconnected
    mv      t0, a0
    mv      a0, s1
    li      a7, SYS_CLOSE
    ecall
    mv      a0, t0
    j       .Lreturn
.Lconnected:
    mv      a0, s1
.Lreturn:
    ld      s1, 0(sp)
    ld      ra, 8(sp)
    addi    sp, sp, 32
    ret
    .size   local_connect, .-local_connect

# send_request takes fd a0, span a1 and length a2. Return zero or
# negative errno. The peer may have received a prefix on error.
    .global send_request
    .type   send_request, @function
send_request:
    mv      a6, a0
    li      a3, MSG_NOSIGNAL
    li      a4, 0
    li      a5, 0
    li      a7, SYS_SENDTO
.Lsend:
    beqz    a2, .Lsent
    mv      a0, a6
    ecall
    li      t6, -EINTR
    beq     a0, t6, .Lsend
    bltz    a0, .Lerror
    beqz    a0, .Lstalled
    add     a1, a1, a0
    sub     a2, a2, a0
    j       .Lsend
.Lstalled:
    li      a0, -5                  # EIO if no progress was possible
.Lerror:
    ret
.Lsent:
    li      a0, 0
    ret
    .size   send_request, .-send_request

    .section .note.GNU-stack,"",@progbits
