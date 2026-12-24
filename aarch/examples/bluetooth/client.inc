// =============================================================================
// Project:      asm-linux-maintenance
// File:         client.inc
// Description:  Connect a prepared endpoint and send a six-byte greeting.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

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

// Process entry. The local macro reads initial argc/argv and sets x1.
// Keep the descriptor in x19 across calls. Exit 0 after sending, 1 on
// failure, or 2 for a usage message. Process exit closes failed sockets.
    .global _start
    .type   _start, %function
_start:
    load_address
    adr     x0, destination
    bl      parse_bdaddr
    cbnz    w0, .Lerror
    .ifdef  RADIO
    mov     x0, #AF_BLUETOOTH
    mov     x2, #PROTOCOL
    .else
    mov     x0, #AF_UNIX
    mov     x2, #0
    .endif
    mov     x1, #SOCKET_TYPE
    mov     x8, #SYS_SOCKET
    svc     #0
    tbnz    x0, #63, .Lerror
    mov     x19, x0
    .ifdef  RADIO
    adr     x1, endpoint
    mov     x2, #ENDPOINT_LEN
    .else
    adr     x1, peer
    mov     x2, #PEER_LEN
    .endif
    mov     x8, #SYS_CONNECT
    svc     #0
    tbnz    x0, #63, .Lerror
    .ifndef RADIO
    mov     x0, #STDOUT             // Expose socket layout only to fixture
    adr     x1, endpoint
    mov     x2, #ENDPOINT_LEN
    bl      write_span
    tbnz    x0, #63, .Lerror
    .endif
    mov     x0, x19
    adr     x1, hello
    mov     x2, #HELLO_LEN
    bl      write_span
    tbnz    x0, #63, .Lerror
    mov     x0, x19
    mov     x8, #SYS_CLOSE
    svc     #0
    mov     x0, #0
    b       .Lexit
.Lerror:
    mov     x0, #STDERR
    adr     x1, failure
    mov     x2, #FAILURE_LEN
    bl      write_span
    mov     x0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
