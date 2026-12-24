# =============================================================================
# Project:      asm-linux-maintenance
# File:         client.inc
# Description:  Connect a prepared endpoint and send a six-byte greeting.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .equ    SYS_SOCKET, 198
    .equ    SYS_CONNECT, 203
    .equ    SYS_CLOSE, 57
    .equ    AF_UNIX, 1
    .equ    STDERR, 2

    .section .rodata
hello:
    .ascii  "hello!"
    .equ    HELLO_LEN, .-hello
failure:
    .ascii  "uh oh\n"
    .equ    FAILURE_LEN, .-failure
    .ifndef RADIO
    .balign 2
peer:
    .short  AF_UNIX
    .asciz  "./peer.sock"
    .equ    PEER_LEN, .-peer
    .endif

    .section .text
    .p2align 2

# Process entry. The local macro reads initial argc/argv and sets a1.
# Keep the descriptor in s1 across calls. Exit 0 after sending, 1 on
# failure, or 2 for a usage message. Process exit closes failed sockets.
    .global _start
    .type   _start, @function
_start:
    load_address
    lla     a0, destination
    call    parse_bdaddr
    bnez    a0, .Lerror
    .ifdef  RADIO
    li      a0, AF_BLUETOOTH
    li      a2, PROTOCOL
    .else
    li      a0, AF_UNIX
    li      a2, 0
    .endif
    li      a1, SOCKET_TYPE
    li      a7, SYS_SOCKET
    ecall
    bltz    a0, .Lerror
    mv      s1, a0
    .ifdef  RADIO
    lla     a1, endpoint
    lla     a2, endpoint_end
    sub     a2, a2, a1
    .else
    lla     a1, peer
    li      a2, PEER_LEN
    .endif
    li      a7, SYS_CONNECT
    ecall
    bltz    a0, .Lerror
    .ifndef RADIO
    li      a0, STDOUT              # Expose socket layout only to fixture
    lla     a1, endpoint
    lla     a2, endpoint_end
    sub     a2, a2, a1
    call    write_span
    bltz    a0, .Lerror
    .endif
    mv      a0, s1
    lla     a1, hello
    li      a2, HELLO_LEN
    call    write_span
    bltz    a0, .Lerror
    mv      a0, s1
    li      a7, SYS_CLOSE
    ecall
    li      a0, 0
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

    .section .note.GNU-stack,"",@progbits
