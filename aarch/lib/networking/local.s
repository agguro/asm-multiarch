// =============================================================================
// Project:      asm-linux-maintenance
// File:         local.s
// Description:  IPv4 stream helpers restricted to the loopback address.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .include "linux/file.inc"
    .include "networking/socket.inc"
    .section .text
    .p2align 2
// local_address takes a NUL-terminated port at x0 and 16 writable
// bytes at x1. Return zero or -EINVAL, leaving output intact on error.
// All helpers may change volatile integer registers and NZCV.
    .global local_address
    .type   local_address, %function
local_address:
    mov     w2, #0
    mov     w3, #5
    mov     w4, #10
.Ldigit:
    ldrb    w5, [x0], #1
    cbz     w5, .Lport
    cbz     w3, .Lbad
    sub     w5, w5, #'0'
    cmp     w5, #9
    b.hi    .Lbad
    madd    w2, w2, w4, w5
    sub     w3, w3, #1
    b       .Ldigit
.Lport:
    cmp     w2, #1024
    b.lo    .Lbad
    lsr     w3, w2, #16
    cbnz    w3, .Lbad
    mov     w3, #AF_INET
    strh    w3, [x1]
    rev16   w2, w2                  // Only the port needs byte reversal
    strh    w2, [x1, #2]
    mov     w3, #127
    movk    w3, #0x0100, lsl #16
    str     w3, [x1, #4]
    str     xzr, [x1, #8]
    mov     x0, #0
    ret
.Lbad:
    mov     x0, #-22
    ret
    .size   local_address, .-local_address

// local_connect takes the port string in x0. Return an owned socket
// in x0, closing it on failure while retaining the negative errno.
    .global local_connect
    .type   local_connect, %function
local_connect:
    stp     x19, x30, [sp, #-32]!
    add     x1, sp, #16
    bl      local_address
    cbnz    x0, .Lreturn
    mov     w0, #AF_INET
    mov     w1, #SOCK_STREAM
    mov     w2, #0
    mov     x8, #SYS_SOCKET
    svc     #0
    tbnz    x0, #63, .Lreturn
    mov     x19, x0
    add     x1, sp, #16
    mov     x2, #SIN_SIZE
    mov     x8, #SYS_CONNECT
    svc     #0
    cbz     x0, .Lconnected
    mov     x9, x0
    mov     x0, x19
    mov     x8, #SYS_CLOSE
    svc     #0
    mov     x0, x9
    b       .Lreturn
.Lconnected:
    mov     x0, x19
.Lreturn:
    ldp     x19, x30, [sp], #32
    ret
    .size   local_connect, .-local_connect

// send_request takes fd x0, span x1 and length x2. Return zero or
// negative errno. The peer may have received a prefix on error.
    .global send_request
    .type   send_request, %function
send_request:
    mov     x6, x0
    mov     w3, #MSG_NOSIGNAL
    mov     x4, #0
    mov     x5, #0
    mov     x8, #SYS_SENDTO
.Lsend:
    cbz     x2, .Lsent
    mov     x0, x6
    svc     #0
    cmn     x0, #EINTR
    b.eq    .Lsend
    tbnz    x0, #63, .Lerror
    cbz     x0, .Lstalled
    add     x1, x1, x0
    sub     x2, x2, x0
    b       .Lsend
.Lstalled:
    mov     x0, #-5                 // EIO if no progress was possible
.Lerror:
    ret
.Lsent:
    mov     x0, #0
    ret
    .size   send_request, .-send_request

    .section .note.GNU-stack,"",%progbits
