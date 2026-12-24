// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Resolve an existing ACL handle and acknowledge a flush timeout.
// Memory Layout:
//   Stack bytes 0..63 hold the connection request, 64..71 the command,
//   and 72..330 the event with room to detect an oversized reply.
// Architecture: AArch64 | Armv8-A Linux AAPCS64 little endian
// =============================================================================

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
    .short  AF_BLUETOOTH, 0, 0      // hci0, raw channel
    .balign 4
filter:
    .long   1<<4, 1<<14, 0          // Event packets, command complete
    .short  WRITE_FLUSH, 0
    .balign 8
deadline:
    .quad   2, 0                    // Two-second receive timeout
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

// Process entry. The hardware build requires an explicit peer argument.
// The fixture uses only its private Unix socket. Exit 0 on success or 1
// for invalid input, protocol errors or failed output.
    .global _start
    .type   _start, %function
_start:
    .ifdef  RADIO
    ldr     x0, [sp]
    cmp     x0, #2
    b.ne    .Lerror
    adr     x0, address
    ldr     x1, [sp, #16]
    bl      parse_bdaddr
    cbnz    w0, .Lerror
    mov     w1, #1600               // One second in 625 microsecond units
    .else
    mov     w1, #4000               // Historical value for the fixture only
    .endif
    adr     x0, address
    bl      set_flush_timeout
    cbnz    x0, .Lerror
    mov     x0, #STDOUT
    adr     x1, success
    mov     x2, #SUCCESS_LEN
    bl      write_span
    lsr     x0, x0, #63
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

// set_flush_timeout takes six socket-order bytes at x0 and timeout w1.
// The radio build allows 0..2047 units. Return 0 for an acknowledged
// change or negative errno in x0. Clobbers x0-x8 and NZCV. Linux svc
// preserves x5 (descriptor) and x6 (handle). No new ACL is established.
    .global set_flush_timeout
    .type   set_flush_timeout, %function
set_flush_timeout:
    .cfi_startproc
    sub     sp, sp, #FRAME
    .cfi_def_cfa_offset FRAME
    .ifdef  RADIO
    cmp     w1, #0x7ff
    b.hi    .Linvalid
    .endif
    strh    w1, [sp, #COMMAND+6]
    ldr     w2, [x0]
    str     w2, [sp]
    ldrh    w2, [x0, #4]
    strh    w2, [sp, #4]
    mov     w2, #1                  // ACL_LINK, then one padding byte
    strh    w2, [sp, #6]
    .ifdef  RADIO
    mov     x0, #AF_BLUETOOTH
    mov     x1, #SOCK_RAW
    mov     x2, #BTPROTO_HCI
    .else
    mov     x0, #AF_UNIX
    mov     x1, #SOCK_SEQPACKET
    mov     x2, #0
    .endif
    mov     x8, #SYS_SOCKET
    svc     #0
    tbnz    x0, #63, .Lreturn
    mov     x5, x0
    .ifdef  RADIO
    adr     x1, adapter
    mov     x2, #6
    mov     x8, #SYS_BIND
    svc     #0
    cbnz    x0, .Lclose
    mov     x0, x5
    mov     w1, #0x48d5             // HCIGETCONNINFO = 0x800448d5
    movk    w1, #0x8004, lsl #16
    mov     x2, sp
    mov     x8, #SYS_IOCTL
    svc     #0
    tbnz    x0, #63, .Lclose
    ldrh    w6, [sp, #8]
    mov     x0, x5
    mov     x1, #0                  // SOL_HCI
    mov     x2, #HCI_FILTER
    adr     x3, filter
    mov     x4, #16
    mov     x8, #SYS_SETSOCKOPT
    svc     #0
    cbnz    x0, .Lclose
    mov     x0, x5
    mov     x1, #SOL_SOCKET
    mov     x2, #SO_RCVTIMEO
    adr     x3, deadline
    mov     x4, #16
    mov     x8, #SYS_SETSOCKOPT
    svc     #0
    cbnz    x0, .Lclose
    .else
    adr     x1, peer
    mov     x2, #PEER_LEN
    mov     x8, #SYS_CONNECT
    svc     #0
    cbnz    x0, .Lclose
    mov     x0, x5
    mov     x1, sp
    mov     x2, #8
    mov     x8, #SYS_WRITE
    svc     #0
    cmp     x0, #8
    b.ne    .Lio
    mov     x0, x5
    add     x1, sp, #EVENT
    mov     x2, #11
    mov     x8, #SYS_READ
    svc     #0
    cmp     x0, #10
    b.ne    .Lio
    ldr     x2, [sp]
    ldr     x3, [x1]
    cmp     x2, x3
    b.ne    .Lio
    ldrh    w6, [x1, #8]
    .endif

    mov     w2, #1                  // Command packet
    strb    w2, [sp, #COMMAND]
    mov     w7, #WRITE_FLUSH
    sturh   w7, [sp, #COMMAND+1]
    mov     w2, #4                  // Two 16-bit parameters
    strb    w2, [sp, #COMMAND+3]
    strh    w6, [sp, #COMMAND+4]
    mov     x0, x5
    add     x1, sp, #COMMAND
    mov     x2, #8
    mov     x8, #SYS_WRITE
    svc     #0
    cmp     x0, #8
    b.ne    .Lio
.Lreceive:
    mov     x0, x5
    add     x1, sp, #EVENT
    mov     x2, #259
    mov     x8, #SYS_READ
    svc     #0
    cmp     x0, #3
    b.lt    .Lio
    ldrb    w2, [x1]
    cmp     w2, #4
    b.ne    .Lio
    ldrb    w2, [x1, #2]
    add     w2, w2, #3
    cmp     x0, x2
    b.ne    .Lio
    ldrb    w2, [x1, #1]
    cmp     w2, #14                 // Command Complete
    b.ne    .Lreceive
    cmp     x0, #6
    b.lo    .Lio
    ldrh    w2, [x1, #4]
    cmp     w2, w7
    b.ne    .Lreceive
    cmp     x0, #9
    b.ne    .Lio
    ldrb    w2, [x1, #6]
    cbnz    w2, .Lio
    ldurh   w2, [x1, #7]
    cmp     w2, w6
    b.ne    .Lio
    mov     x0, #0
    b       .Lclose
.Lio:
    mov     x0, #-EIO
.Lclose:
    mov     x3, x0
    mov     x0, x5
    mov     x8, #SYS_CLOSE
    svc     #0
    mov     x0, x3
    b       .Lreturn
.Linvalid:
    mov     x0, #-EINVAL
.Lreturn:
    add     sp, sp, #FRAME
    .cfi_def_cfa_offset 0
    ret
    .cfi_endproc
    .size   set_flush_timeout, .-set_flush_timeout

    .section .note.GNU-stack,"",%progbits
