// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Demonstrate a fixed FTP control dialogue with a local fixture.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .rodata
connected:
    .ascii  "Connected\n"
    .equ    connected_len, .-connected
closed:
    .ascii  "Connection closed\n"
    .equ    closed_len, .-closed
failure:
    .ascii  "local dialogue failed\n"
    .equ    failure_len, .-failure

// Length-prefixed commands share the same receive and display path.
    .macro  command line
    .byte   2f-1f
1:
    .ascii  "\line\r\n"
2:
    .endm
commands:
    command "CWD fixture"
    command "USER fixture"
    command "PASS synthetic"
    command "SYST"
    command "PASV"
    command "PWD"
    command "CWD fixture"
    command "PWD"
    command "QUIT"
    .byte   0
    .section .bss
buffer:
    .skip   256

    .include "linux.inc"
    .include "linux/file.inc"
    .include "networking/socket.inc"
    .section .text
    .p2align 2
// Take one loopback port. Display each complete reply before sending
// the next fixed control line. Never initiate a data connection.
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
    adr     x20, commands
    adr     x21, buffer
    mov     w0, #STDOUT
    adr     x1, connected
    mov     x2, #connected_len
    bl      write_span
    tbnz    x0, #63, .Lfail

    // The greeting comes first. Read one byte at a time to avoid
    // consuming the start of another line in a fragmented stream.
.Lreply:
    mov     x22, #0
.Lmore:
    mov     x0, x19
    add     x1, x21, x22
    mov     x2, #1
    mov     x3, #0
    mov     x4, #0
    mov     x5, #0
    mov     x8, #SYS_RECVFROM
    svc     #0
    cmn     x0, #EINTR
    b.eq    .Lmore
    cmp     x0, #1
    b.ne    .Lfail
    ldrb    w9, [x21, x22]
    add     x22, x22, #1
    cmp     w9, #10
    b.eq    .Lline
    cmp     x22, #256
    b.lo    .Lmore
    b       .Lfail
.Lline:
    mov     w0, #STDOUT
    mov     x1, x21
    mov     x2, x22
    bl      write_span
    tbnz    x0, #63, .Lfail
    ldrb    w2, [x20], #1
    cbz     x2, .Ldone
    mov     x0, x19
    mov     x1, x20
    add     x20, x20, x2
    bl      send_request
    cbz     x0, .Lreply
    b       .Lfail
.Ldone:
    mov     x0, x19
    mov     x8, #SYS_CLOSE
    svc     #0
    mov     w0, #STDOUT
    adr     x1, closed
    mov     x2, #closed_len
    bl      write_span
    tbnz    x0, #63, .Lfail
    mov     w0, #0
    b       .Lexit
.Lfail:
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
