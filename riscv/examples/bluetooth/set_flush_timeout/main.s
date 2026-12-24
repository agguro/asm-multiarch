# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Resolve an existing ACL handle and acknowledge a flush timeout.
# Memory Layout:
#   Stack bytes 0..63 hold the connection request, 64..71 the command,
#   and 72..330 the event with room to detect an oversized reply.
# Architecture: RISC-V 64 | Linux RV64GC LP64D little endian
# =============================================================================

    .include "linux.inc"
    .equ    SYS_SOCKET, 198
    .equ    SYS_BIND, 200
    .equ    SYS_CONNECT, 203
    .equ    SYS_SETSOCKOPT, 208
    .equ    SYS_IOCTL, 29
    .equ    SYS_CLOSE, 57
    .equ    STDERR, 2
    .equ    EIO, 5
    .equ    EINVAL, 22
    .equ    WRITE_FLUSH, 0x0c28
    .equ    COMMAND, 64
    .equ    EVENT, 72
    .equ    FRAME, 336

    .section .rodata
    .ifdef  RADIO
    .equ    AF_BLUETOOTH, 31
    .equ    SOCK_RAW, 3
    .equ    BTPROTO_HCI, 1
    .equ    HCI_FILTER, 2
    .equ    SO_RCVTIMEO, 20
    .equ    SOL_SOCKET, 1
adapter:
    .short  AF_BLUETOOTH, 0, 0      # hci0, raw channel
    .balign 4
filter:
    .long   1<<4, 1<<14, 0          # Event packets, command complete
    .short  WRITE_FLUSH, 0
    .balign 8
deadline:
    .quad   2, 0                    # Two-second receive timeout
success:
    .ascii  "Flush timeout successfully configured!\n"
    .equ    SUCCESS_LEN, .-success
failure:
    .ascii  "Expected an existing ACL connection on an isolated test adapter.\n"
    .equ    FAILURE_LEN, .-failure
    .section .bss
address:
    .skip   6
    .else
    .equ    AF_UNIX, 1
    .equ    SOCK_SEQPACKET, 5
peer:
    .short  AF_UNIX
    .asciz  "./controller.sock"
    .equ    PEER_LEN, .-peer
address:
    .byte   0x5e, 0x4d, 0x3c, 0x2b, 0x1a, 0x02
success:
    .ascii  "Fixture accepted flush timeout.\n"
    .equ    SUCCESS_LEN, .-success
failure:
    .ascii  "controller fixture error\n"
    .equ    FAILURE_LEN, .-failure
    .endif

    .section .text
    .p2align 2

# Process entry. The hardware build requires an explicit peer argument.
# The fixture uses only its private Unix socket. Exit 0 on success or 1
# for invalid input, protocol errors or failed output.
    .global _start
    .type   _start, @function
_start:
    .ifdef  RADIO
    ld      a0, 0(sp)
    li      t6, 2
    bne     a0, t6, .Lerror
    lla     a0, address
    ld      a1, 16(sp)
    call    parse_bdaddr
    bnez    a0, .Lerror
    li      a1, 1600                # One second in 625 microsecond units
    .else
    li      a1, 4000                # Historical value for the fixture only
    .endif
    lla     a0, address
    call    set_flush_timeout
    bnez    a0, .Lerror
    li      a0, STDOUT
    lla     a1, success
    li      a2, SUCCESS_LEN
    call    write_span
    srli    a0, a0, 63
    j       .Lexit
.Lerror:
    li      a0, STDERR
    lla     a1, failure
    li      a2, FAILURE_LEN
    call    write_span
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

# set_flush_timeout takes six socket-order bytes at a0 and timeout a1.
# The radio build allows 0..2047 units. Return 0 for an acknowledged
# change or negative errno in a0. Clobbers a0-a7 and t5-t6. Linux ecall
# preserves a5 (descriptor) and a6 (handle). No new ACL is established.
    .global set_flush_timeout
    .type   set_flush_timeout, @function
set_flush_timeout:
    .cfi_startproc
    addi    sp, sp, -FRAME
    .cfi_def_cfa_offset FRAME
    .ifdef  RADIO
    li      t6, 0x7ff
    bgtu    a1, t6, .Linvalid
    .endif
    sh      a1, COMMAND+6(sp)
    # Byte buffers may have arbitrary alignment.
    .irp    i, 0, 1, 2, 3, 4, 5
    lbu     a2, \i(a0)
    sb      a2, \i(sp)
    .endr
    li      a2, 1                   # ACL_LINK, then one padding byte
    sh      a2, 6(sp)
    .ifdef  RADIO
    li      a0, AF_BLUETOOTH
    li      a1, SOCK_RAW
    li      a2, BTPROTO_HCI
    .else
    li      a0, AF_UNIX
    li      a1, SOCK_SEQPACKET
    li      a2, 0
    .endif
    li      a7, SYS_SOCKET
    ecall
    bltz    a0, .Lreturn
    mv      a5, a0
    .ifdef  RADIO
    lla     a1, adapter
    li      a2, 6
    li      a7, SYS_BIND
    ecall
    bnez    a0, .Lclose
    mv      a0, a5
    li      a1, 0x800448d5              # HCIGETCONNINFO = 0x800448d5
    mv      a2, sp
    li      a7, SYS_IOCTL
    ecall
    bltz    a0, .Lclose
    lhu     a6, 8(sp)
    mv      a0, a5
    li      a1, 0                   # SOL_HCI
    li      a2, HCI_FILTER
    lla     a3, filter
    li      a4, 16
    li      a7, SYS_SETSOCKOPT
    ecall
    bnez    a0, .Lclose
    mv      a0, a5
    li      a1, SOL_SOCKET
    li      a2, SO_RCVTIMEO
    lla     a3, deadline
    li      a4, 16
    li      a7, SYS_SETSOCKOPT
    ecall
    bnez    a0, .Lclose
    .else
    lla     a1, peer
    li      a2, PEER_LEN
    li      a7, SYS_CONNECT
    ecall
    bnez    a0, .Lclose
    mv      a0, a5
    mv      a1, sp
    li      a2, 8
    li      a7, SYS_WRITE
    ecall
    li      t6, 8
    bne     a0, t6, .Lio
    mv      a0, a5
    addi    a1, sp, EVENT
    li      a2, 11
    li      a7, SYS_READ
    ecall
    li      t6, 10
    bne     a0, t6, .Lio
    ld      a2, 0(sp)
    ld      a3, 0(a1)
    bne     a2, a3, .Lio
    lhu     a6, 8(a1)
    .endif

    li      a2, 1                   # Command packet
    sb      a2, COMMAND(sp)
    li      t5, WRITE_FLUSH
    sb      t5, COMMAND+1(sp)
    srli    a2, t5, 8
    sb      a2, COMMAND+2(sp)
    li      a2, 4                   # Two 16-bit parameters
    sb      a2, COMMAND+3(sp)
    sh      a6, COMMAND+4(sp)
    mv      a0, a5
    addi    a1, sp, COMMAND
    li      a2, 8
    li      a7, SYS_WRITE
    ecall
    li      t6, 8
    bne     a0, t6, .Lio
.Lreceive:
    mv      a0, a5
    addi    a1, sp, EVENT
    li      a2, 259
    li      a7, SYS_READ
    ecall
    li      t6, 3
    blt     a0, t6, .Lio
    lbu     a2, 0(a1)
    li      t6, 4
    bne     a2, t6, .Lio
    lbu     a2, 2(a1)
    addi    a2, a2, 3
    bne     a0, a2, .Lio
    lbu     a2, 1(a1)
    li      t6, 14
    bne     a2, t6, .Lreceive
    li      t6, 6
    bltu    a0, t6, .Lio
    lhu     a2, 4(a1)
    bne     a2, t5, .Lreceive
    li      t6, 9
    bne     a0, t6, .Lio
    lbu     a2, 6(a1)
    bnez    a2, .Lio
    lbu     a2, 7(a1)
    lbu     a3, 8(a1)
    slli    a3, a3, 8
    or      a2, a2, a3
    bne     a2, a6, .Lio
    li      a0, 0
    j       .Lclose
.Lio:
    li      a0, -EIO
.Lclose:
    mv      a3, a0
    mv      a0, a5
    li      a7, SYS_CLOSE
    ecall
    mv      a0, a3
    j       .Lreturn
.Linvalid:
    li      a0, -EINVAL
.Lreturn:
    addi    sp, sp, FRAME
    .cfi_def_cfa_offset 0
    ret
    .cfi_endproc
    .size   set_flush_timeout, .-set_flush_timeout

    .section .note.GNU-stack,"",@progbits
