// =============================================================================
// Project:      asm-linux-maintenance
// File:         stream_client.inc
// Description:  One request and a close-delimited loopback reply.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .include "linux/file.inc"
    .include "networking/socket.inc"
    .equ    SYS_BRK, 214
    .section .rodata
.Lconnected:
    .ascii  "Connected\n"
    .equ    connected_len, .-.Lconnected
.Lclosed:
    .ascii  "\nConnection closed\n"
    .equ    closed_len, .-.Lclosed
.Lerror:
    .ascii  "local stream failed\n"
    .equ    error_len, .-.Lerror
    .ifndef heap_buffer
    .section .bss
.Lbuffer:
    .skip   chunk_size
    .endif

    .section .text
    .p2align 2
// Supply one port argument, request bytes and chunk_size. x19 holds
// the socket and x20 the receive buffer. Exit 1 on local failure.
// Process exit releases all descriptors and memory on the error path.
    .global _start
    .type   _start, %function
_start:
    ldr     x0, [sp]
    cmp     x0, #2
    b.ne    .Lfail
    ldr     x0, [sp, #16]
    bl      local_connect
    tbnz    x0, #63, .Lfail
    mov     x19, x0
    .ifdef  heap_buffer
    mov     w1, #SOL_SOCKET
    mov     w2, #SO_RCVTIMEO
    adr     x3, timeout
    mov     x4, #16                 // Two LP64 timeval fields
    mov     x8, #SYS_SETSOCKOPT
    svc     #0
    cbnz    x0, .Lfail
    mov     x0, #0
    mov     x8, #SYS_BRK
    svc     #0
    mov     x20, x0
    add     x21, x0, #chunk_size
    mov     x0, x21
    svc     #0
    cmp     x0, x21
    b.ne    .Lfail
    .else
    adr     x20, .Lbuffer
    .endif
    .ifndef quiet
    mov     w0, #STDOUT
    adr     x1, .Lconnected
    mov     x2, #connected_len
    bl      write_span
    tbnz    x0, #63, .Lfail
    .endif
    mov     x0, x19
    adr     x1, request
    mov     x2, #request_len
    bl      send_request
    cbnz    x0, .Lfail
.Lnext:
    mov     x0, x19
    mov     x1, x20
    mov     x2, #chunk_size
    mov     x3, #0
    mov     x4, #0
    mov     x5, #0
    mov     x8, #SYS_RECVFROM
    svc     #0
    cmn     x0, #EINTR
    b.eq    .Lnext
    tbnz    x0, #63, .Lfail
    cbz     x0, .Ldone
    mov     x2, x0
    mov     x1, x20
    mov     w0, #STDOUT
    bl      write_span
    tbnz    x0, #63, .Lfail
    b       .Lnext
.Ldone:
    mov     x0, x19
    mov     x8, #SYS_CLOSE
    svc     #0
    .ifdef  heap_buffer
    mov     x0, x20
    mov     x8, #SYS_BRK
    svc     #0
    cmp     x0, x20
    b.ne    .Lfail
    .endif
    .ifndef quiet
    mov     w0, #STDOUT
    adr     x1, .Lclosed
    mov     x2, #closed_len
    bl      write_span
    tbnz    x0, #63, .Lfail
    .endif
    mov     w0, #0
    b       .Lexit
.Lfail:
    mov     w0, #2
    adr     x1, .Lerror
    mov     x2, #error_len
    bl      write_span
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
