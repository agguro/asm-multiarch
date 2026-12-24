// =============================================================================
// Project:      asm-linux-maintenance
// File:         local_probe.s
// Description:  Probe address guards or a single disposable loopback stream.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .include "networking/socket.inc"
    .section .data
    .balign 8
result:
    .quad   0
    .fill   18, 1, '!'
    .section .bss
payload:
    .skip   2048

    .section .text
    .p2align 2
// A single port argument requests address bytes only. An additional
// argument selects the transfer and local write-shutdown test.
    .global _start
    .type   _start, %function
_start:
    ldr     x9, [sp]
    cmp     x9, #2
    b.lo    .Lbad
    ldr     x0, [sp, #16]
    b.hi    .Ltransfer
    adr     x19, result
    add     x1, x19, #9
    bl      local_address
    str     x0, [x19]
    mov     w0, #STDOUT
    mov     x1, x19
    mov     x2, #26
    bl      write_span
    cmp     x0, #26
    b.eq    .Lok
    b       .Lbad
.Ltransfer:
    bl      local_connect
    tbnz    x0, #63, .Lbad
    mov     x19, x0
    adr     x20, payload
    mov     x2, #0
.Lfill:
    strb    w2, [x20, x2]
    add     x2, x2, #1
    cmp     x2, #2048
    b.lo    .Lfill
    mov     x1, x20
    mov     x2, #0
    bl      send_request
    cbnz    x0, .Lbad
    mov     x0, x19
    mov     x1, x20
    mov     x2, #2048
    bl      send_request
    cbnz    x0, .Lbad
    mov     x0, x19
    mov     w1, #SHUT_WR
    mov     x8, #SYS_SHUTDOWN
    svc     #0
    cbnz    x0, .Lbad
    mov     x0, x19
    mov     x1, x20
    mov     x2, #1
    bl      send_request
    cmn     x0, #32                 // Expect EPIPE without SIGPIPE
    b.ne    .Lbad
.Lok:
    mov     w0, #0
    b       .Lexit
.Lbad:
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
