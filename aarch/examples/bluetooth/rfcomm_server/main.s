// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Accept one stream, print its peer and bracket the first read.
// Memory Layout:
//   The address field includes space for a newline. Payload space includes
//   two extra bytes for the closing bracket and newline after a full read.
// Architecture: AArch64 | Armv8-A Linux AAPCS64 little endian
// =============================================================================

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
    .skip   6                       // Any local adapter
    .byte   1, 0                    // Channel one and padding
    .else
    .short  AF_UNIX
path:
    .asciz  "./peer.sock"
    .endif
    .equ    LOCAL_LEN, .-local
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
    .equ    ACCEPTED_LEN, .-accepted
message:
    .ascii  "received ["
payload:
    .skip   LIMIT+2

    .section .text
    .p2align 2

// Process entry, no arguments. Save listener in x19 and peer in x20.
// Exit 0 after one read including EOF, 1 on error. Process exit closes
// both descriptors. Only the fixture removes its successfully bound path.
    .global _start
    .type   _start, %function
_start:
    .ifdef  RADIO
    mov     x0, #AF_BLUETOOTH
    mov     x2, #BTPROTO_RFCOMM
    .else
    mov     x0, #AF_UNIX
    mov     x2, #0
    .endif
    mov     x1, #SOCK_STREAM
    mov     x8, #SYS_SOCKET
    svc     #0
    tbnz    x0, #63, .Lfail
    mov     x19, x0
    adr     x1, local
    mov     x2, #LOCAL_LEN
    mov     x8, #SYS_BIND
    svc     #0
    cbnz    x0, .Lfail
    mov     x0, x19
    mov     x1, #1
    mov     x8, #SYS_LISTEN
    svc     #0
    cbnz    x0, .Lerror
    .ifndef RADIO
    mov     x0, #STDERR
    adr     x1, ready
    mov     x2, #READY_LEN
    bl      write_span
    tbnz    x0, #63, .Lerror
    .endif
    mov     x0, x19
    .ifdef  RADIO
    adr     x1, remote
    adr     x2, length
    .else
    mov     x1, xzr
    mov     x2, xzr
    .endif
    mov     x8, #SYS_ACCEPT
    svc     #0
    tbnz    x0, #63, .Lerror
    mov     x20, x0
    adr     x0, address
    adr     x1, remote+2
    bl      format_bdaddr
    adr     x1, address
    mov     w2, #10
    strb    w2, [x1, #17]           // Replace terminator with newline
    mov     x0, #STDERR
    adr     x1, accepted
    mov     x2, #ACCEPTED_LEN
    bl      write_span
    tbnz    x0, #63, .Lerror
.Lread:
    mov     x0, x20
    adr     x1, payload
    mov     x2, #LIMIT
    mov     x8, #SYS_READ
    svc     #0
    cmn     x0, #EINTR
    b.eq    .Lread
    tbnz    x0, #63, .Lerror
    cbz     x0, .Lok
    add     x2, x1, x0
    mov     w3, #']'
    strb    w3, [x2], #1
    mov     w3, #10
    strb    w3, [x2], #1
    adr     x1, message
    sub     x2, x2, x1              // Count bytes, including embedded zeros
    mov     x0, #STDOUT
    bl      write_span
    tbnz    x0, #63, .Lerror
.Lok:
    mov     x19, #0
    b       .Lrelease
.Lerror:
    mov     x19, #1
.Lrelease:
    .ifndef RADIO
    mov     x0, #AT_FDCWD
    adr     x1, path
    mov     x2, #0
    mov     x8, #SYS_UNLINKAT
    svc     #0
    cbnz    x0, .Lfail
    .endif
    mov     x0, x19
    b       .Lexit
.Lfail:
    mov     x0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
