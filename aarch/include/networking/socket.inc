// =============================================================================
// Project:      asm-linux-maintenance
// File:         socket.inc
// Description:  Linux AArch64 socket calls and IPv4 stream constants.
// Architecture: AArch64 | Armv8-A Linux LP64
// =============================================================================

    .equ    SYS_SOCKET, 198
    .equ    SYS_BIND, 200
    .equ    SYS_LISTEN, 201
    .equ    SYS_ACCEPT, 202
    .equ    SYS_CONNECT, 203
    .equ    SYS_SENDTO, 206
    .equ    SYS_RECVFROM, 207
    .equ    SYS_SETSOCKOPT, 208
    .equ    SYS_SHUTDOWN, 210
    .equ    AF_INET, 2
    .equ    SOCK_STREAM, 1
    .equ    MSG_NOSIGNAL, 0x4000
    .equ    SOL_SOCKET, 1
    .equ    SO_RCVTIMEO, 20
    .equ    SHUT_WR, 1
    .equ    SIN_SIZE, 16
