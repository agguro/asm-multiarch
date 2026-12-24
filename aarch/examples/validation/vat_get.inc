// =============================================================================
// Project:      asm-linux-maintenance
// File:         vat_get.inc
// Description:  Stage a loopback GET response through a pipe and program break.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .data
request:
    .ascii  "GET /check/"
country:
    .ascii  "XX/"
number:
    .ascii  "0000000000/XX/0000000000 HTTP/1.1\r\n"
    .ascii  "Host: localhost\r\nAccept: application/json\r\n"
    .ascii  "Accept-Language: en-US,en;q=0.5\r\nConnection: close\r\n\r\n"
    .equ    request_len, .-request
    .section .rodata
failure:
    .ascii  "local request failed\n"
    .equ    failure_len, .-failure
    .section .bss
    .balign 8
pipefds:
    .skip   8
chunk:
    .skip   100

    .include "linux.inc"
    .include "linux/file.inc"
    .include "networking/socket.inc"
    .equ    SYS_PIPE2, 59
    .equ    SYS_BRK, 214
    .equ    LIMIT, 1048576

    .section .text
    .p2align 2
// Take a single loopback port. The consumer prepares the request
// before connecting and emits from x20 (start) and x21 (length).
// Exit releases both pipe ends. Any local error returns status one.
    .global _start
    .type   _start, %function
_start:
    ldr     x0, [sp]
    cmp     x0, #2
    b.ne    .Lfailure
    prepare
    adr     x22, pipefds
    mov     x0, x22
    mov     x1, #0
    mov     x8, #SYS_PIPE2
    svc     #0
    cbnz    x0, .Lfailure
    ldr     x0, [sp, #16]
    bl      local_connect
    tbnz    x0, #63, .Lfailure
    mov     x19, x0
    adr     x1, request
    mov     x2, #request_len
    bl      send_request
    cbnz    x0, .Lfailure
    mov     x0, #0
    mov     x8, #SYS_BRK
    svc     #0
    mov     x20, x0
    add     x21, x0, #LIMIT
    mov     x0, x21
    svc     #0
    cmp     x0, x21
    b.ne    .Lfailure
    mov     x21, #0
    adr     x23, chunk
.Lreceive:
    mov     x0, x19
    mov     x1, x23
    mov     x2, #100
    mov     x3, #0
    mov     x4, #0
    mov     x5, #0
    mov     x8, #SYS_RECVFROM
    svc     #0
    cmn     x0, #EINTR
    b.eq    .Lreceive
    tbnz    x0, #63, .Lfailure
    cbz     x0, .Lcomplete
    mov     x24, x0
    add     x9, x21, x24
    cmp     x9, #LIMIT
    b.hi    .Lfailure

    // Drain every chunk immediately so the single writer never
    // needs to wait for itself to free space in the pipe.
    mov     x2, x24
    mov     x1, x23
    ldr     w0, [x22, #4]
    bl      write_span
    tbnz    x0, #63, .Lfailure
    ldr     w0, [x22]
    mov     x1, x23
    mov     x2, x24
    bl      read_exact
    cbnz    x0, .Lfailure
    mov     x9, #0
.Lcopy:
    ldrb    w10, [x23, x9]
    strb    w10, [x20, x21]
    add     x21, x21, #1
    add     x9, x9, #1
    cmp     x9, x24
    b.lo    .Lcopy
    b       .Lreceive
.Lcomplete:
    mov     x0, x19
    mov     x8, #SYS_CLOSE
    svc     #0
    emit
    mov     x0, x20
    mov     x8, #SYS_BRK
    svc     #0
    cmp     x0, x20
    b.ne    .Lfailure
    mov     w0, #0
    b       .Lexit
.Lfailure:
    mov     w0, #2
    adr     x1, failure
    mov     x2, #failure_len
    bl      write_span
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
