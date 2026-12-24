# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Accept one stream, print its peer and bracket the first read.
# Memory Layout:
#   The address field includes space for a newline. Payload space includes
#   two extra bytes for the closing bracket and newline after a full read.
# Architecture: RISC-V 64 | Linux RV64GC LP64D little endian
# =============================================================================

    .include "linux.inc"
    .equ    SYS_SOCKET, 198
    .equ    SYS_BIND, 200
    .equ    SYS_LISTEN, 201
    .equ    SYS_ACCEPT, 202
    .equ    SYS_UNLINKAT, 35
    .equ    AT_FDCWD, -100
    .equ    STDERR, 2
    .equ    AF_UNIX, 1
    .equ    AF_BLUETOOTH, 31
    .equ    SOCK_STREAM, 1
    .equ    BTPROTO_RFCOMM, 3
    .equ    LIMIT, 1024

    .section .rodata
    .balign 2
local:
    .ifdef  RADIO
    .short  AF_BLUETOOTH
    .skip   6                       # Any local adapter
    .byte   1, 0                    # Channel one and padding
    .else
    .short  AF_UNIX
path:
    .asciz  "./peer.sock"
    .endif
local_end:
ready:
    .ascii  "ready\n"
    .equ    READY_LEN, .-ready

    .section .data
    .balign 4
length:
    .long   10
remote:
    .short  AF_BLUETOOTH
    .ifdef  RADIO
    .skip   8
    .else
    .byte   0x5e, 0x4d, 0x3c, 0x2b, 0x1a, 0x02, 1, 0
    .endif
accepted:
    .ascii  "accepted connection from "
address:
    .skip   18
accepted_end:
message:
    .ascii  "received ["
payload:
    .skip   LIMIT+2

    .section .text
    .p2align 2

# Process entry, no arguments. Save listener in s1 and peer in s2.
# Exit 0 after one read including EOF, 1 on error. Process exit closes
# both descriptors. Only the fixture removes its successfully bound path.
    .global _start
    .type   _start, @function
_start:
    .ifdef  RADIO
    li      a0, AF_BLUETOOTH
    li      a2, BTPROTO_RFCOMM
    .else
    li      a0, AF_UNIX
    li      a2, 0
    .endif
    li      a1, SOCK_STREAM
    li      a7, SYS_SOCKET
    ecall
    bltz    a0, .Lfail
    mv      s1, a0
    lla     a1, local
    lla     a2, local_end
    sub     a2, a2, a1
    li      a7, SYS_BIND
    ecall
    bnez    a0, .Lfail
    mv      a0, s1
    li      a1, 1
    li      a7, SYS_LISTEN
    ecall
    bnez    a0, .Lerror
    .ifndef RADIO
    li      a0, STDERR
    lla     a1, ready
    li      a2, READY_LEN
    call    write_span
    bltz    a0, .Lerror
    .endif
    mv      a0, s1
    .ifdef  RADIO
    lla     a1, remote
    lla     a2, length
    .else
    mv      a1, zero
    mv      a2, zero
    .endif
    li      a7, SYS_ACCEPT
    ecall
    bltz    a0, .Lerror
    mv      s2, a0
    lla     a0, address
    lla     a1, remote+2
    call    format_bdaddr
    lla     a1, address
    li      a2, 10
    sb      a2, 17(a1)              # Replace terminator with newline
    li      a0, STDERR
    lla     a1, accepted
    lla     a2, accepted_end
    sub     a2, a2, a1
    call    write_span
    bltz    a0, .Lerror
.Lread:
    mv      a0, s2
    lla     a1, payload
    li      a2, LIMIT
    li      a7, SYS_READ
    ecall
    li      t6, -EINTR
    beq     a0, t6, .Lread
    bltz    a0, .Lerror
    beqz    a0, .Lok
    add     a2, a1, a0
    li      a3, ']'
    sb      a3, 0(a2)
    addi    a2, a2, 1
    li      a3, 10
    sb      a3, 0(a2)
    addi    a2, a2, 1
    lla     a1, message
    sub     a2, a2, a1              # Count bytes, including embedded zeros
    li      a0, STDOUT
    call    write_span
    bltz    a0, .Lerror
.Lok:
    li      s1, 0
    j       .Lrelease
.Lerror:
    li      s1, 1
.Lrelease:
    .ifndef RADIO
    li      a0, AT_FDCWD
    lla     a1, path
    li      a2, 0
    li      a7, SYS_UNLINKAT
    ecall
    bnez    a0, .Lfail
    .endif
    mv      a0, s1
    j       .Lexit
.Lfail:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
