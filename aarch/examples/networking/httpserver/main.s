// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Fork a child per loopback connection and show its first read.
// Author:       Agguro, socket update 4/11/2014, inspired by asmutils-0.18 httpd
// License:      GNU General Public License, version 2
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .rodata
version:
    .ascii  "demo httpserver v0.1 (by Agguro)\n"
    .ascii  "inspir(at)ed by asmutils(c) (see:http://asm.sourceforge.net/asmutils.html)\n"
    .ascii  "license: GNU General Public License, version 2\n"
    .ascii  "(https://www.gnu.org/licenses/old-licenses/gpl-2.0-standalone.html)\n"
    .equ    version_len, .-version
ready:
    .ascii  "starting...\nserver is listening"
newline:
    .byte   10
    .equ    ready_len, .-ready
failure:
    .ascii  "httpserver error\n"
    .equ    failure_len, .-failure
    .balign 8
delay:
    .quad   0, 100000000
    .macro  cookies
    .ascii  "Set-Cookie: UserID=XYZ\r\nSet-Cookie: Password=*****\r\n"
    .ascii  "Set-Cookie: Domain=localhost\r\nSet-Cookie: Path=/\r\n"
    .endm
reply:
    .ascii  "HTTP/1.1 200 OK\r\nServer: demo web server\r\n"
    .ifdef  basics
    cookies
    .endif
    .ascii  "Content-Length: "
    .byte   48+body_len/100, 48+body_len/10%10, 48+body_len%10
    .ascii  "\r\nContent-Type: text/html\r\n"
    .ifndef basics
    cookies
    .endif
    .ascii  "Connection: close\r\n\r\n"
body:
    .ascii  "<!DOCTYPE html><html><head><title>demo webserver</title></head>"
    .ascii  "<body><h1>Demo webserver</h1><form method=\"post\" action=\"/"
    .ifdef  basics
    .ascii  "?t=1"
    .endif
    .ascii  "\"><input type=\"text\" name=\"inputfield\" value=\"type something\" />"
    .ascii  "<button type=\"submit\" name=\"submit\" value=\"name\">Send data</button>"
    .ascii  "</form></body></html>"
    .equ    body_len, .-body
    .equ    reply_len, .-reply

    .section .bss
    .balign 8
address:
    .skip   16
watch:
    .skip   8
buffer:
    .skip   1024

    .include "linux.inc"
    .include "linux/file.inc"
    .include "networking/socket.inc"
    .equ    SYS_PPOLL, 73
    .equ    SYS_NANOSLEEP, 101
    .equ    SYS_CLONE, 220
    .equ    SYS_WAIT4, 260
    .equ    SIGCHLD, 17
    .equ    WNOHANG, 1
    .equ    POLLIN, 1

    .section .rodata
suffix:
    .asciz  "ersion"
loop_option:
    .asciz  "loop"

    .section .text
    .p2align 2
// Supply a loopback port and optionally "loop", or a version option.
// x19 listener, x20 accepted fd, x21 loop flag, x22 retries or PID.
// Child and parent have separate descriptor tables and address spaces.
    .global _start
    .type   _start, %function
_start:
    ldr     x9, [sp]
    cmp     x9, #2
    b.lo    .Lfail
    ldr     x0, [sp, #16]
    ldrb    w9, [x0]
    cmp     w9, #'-'
    b.ne    .Lport
    ldrb    w9, [x0, #1]
    cmp     w9, #'v'
    b.ne    .Lfail
    add     x0, x0, #2
    ldrb    w9, [x0]
    cbz     w9, .Lversion
    adr     x1, suffix
    bl      match
    b.ne    .Lfail
.Lversion:
    mov     w0, #STDOUT
    adr     x1, version
    mov     x2, #version_len
    bl      write_span
    lsr     x0, x0, #63
    b       .Lexit
.Lport:
    adr     x1, address
    bl      local_address
    cbnz    x0, .Lfail
    mov     w21, #0
    ldr     x9, [sp]
    cmp     x9, #2
    b.eq    .Lsocket
    cmp     x9, #3
    b.ne    .Lfail
    ldr     x0, [sp, #24]
    adr     x1, loop_option
    bl      match
    b.ne    .Lfail
    mov     w21, #1
.Lsocket:
    mov     w0, #AF_INET
    mov     w1, #SOCK_STREAM
    mov     w2, #0
    mov     x8, #SYS_SOCKET
    svc     #0
    tbnz    x0, #63, .Lfail
    mov     x19, x0
    mov     w22, #3
.Lbind:
    mov     x0, x19
    adr     x1, address
    mov     x2, #SIN_SIZE
    mov     x8, #SYS_BIND
    svc     #0
    cbz     x0, .Llisten
    cmn     x0, #98                 // Bounded retry only for EADDRINUSE
    b.ne    .Lfail
    subs    w22, w22, #1
    b.eq    .Lfail
    adr     x0, delay
    mov     x1, #0
    mov     x8, #SYS_NANOSLEEP
    svc     #0
    b       .Lbind
.Llisten:
    mov     x0, x19
    mov     x1, #8
    mov     x8, #SYS_LISTEN
    svc     #0
    cbnz    x0, .Lfail
    mov     w0, #STDOUT
    adr     x1, ready
    mov     x2, #ready_len
    bl      write_span
    tbnz    x0, #63, .Lfail
.Lreap:
    mov     x0, #-1
    mov     x1, #0
    mov     x2, #WNOHANG
    mov     x3, #0
    mov     x8, #SYS_WAIT4
    svc     #0
    cmp     x0, #0
    b.gt    .Lreap
    mov     x0, x19
    mov     x1, #0
    ldr     x2, =200000000
    bl      wait_input
    cmn     x0, #EINTR
    b.eq    .Lreap
    tbnz    x0, #63, .Lfail
    cbz     x0, .Lreap
    mov     x0, x19
    mov     x1, #0
    mov     x2, #0
    mov     x8, #SYS_ACCEPT
    svc     #0
    tbnz    x0, #63, .Lfail
    mov     x20, x0
    // SIGCHLD alone implements fork semantics on Linux AArch64.
    mov     x0, #SIGCHLD
    mov     x1, #0
    mov     x2, #0
    mov     x3, #0
    mov     x4, #0
    mov     x8, #SYS_CLONE
    svc     #0
    tbnz    x0, #63, .Lfail
    cbz     x0, .Lchild
    mov     x22, x0
    mov     x0, x20
    mov     x8, #SYS_CLOSE
    svc     #0
    cbnz    w21, .Lreap
    mov     x0, x22
    bl      wait_child
    tbnz    x0, #63, .Lfail
    cbnz    w1, .Lfail
    b       .Lok
.Lchild:
    mov     x0, x19
    mov     x8, #SYS_CLOSE
    svc     #0
    mov     x0, x20
    mov     x1, #2
    mov     x2, #0
    bl      wait_input
    cmp     x0, #0
    b.le    .Lfail
    mov     x0, x20
    adr     x1, buffer
    mov     x2, #1024
    mov     x8, #SYS_READ
    svc     #0
    cmp     x0, #0
    b.le    .Lfail
    mov     x2, x0
    adr     x1, buffer
    mov     w0, #STDOUT
    bl      write_span
    tbnz    x0, #63, .Lfail
    mov     w0, #STDOUT
    adr     x1, newline
    mov     x2, #1
    bl      write_span
    tbnz    x0, #63, .Lfail
    mov     x0, x20
    adr     x1, reply
    mov     x2, #reply_len
    bl      send_request
    cbnz    x0, .Lfail
.Lok:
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

// Compare terminated strings x0 and x1. Return Z for equality.
// Advances both pointers and changes w2, w3 and flags.
    .type   match, %function
match:
    ldrb    w2, [x0], #1
    ldrb    w3, [x1], #1
    cmp     w2, w3
    b.ne    .Lreturn
    cbnz    w2, match
.Lreturn:
    ret
    .size   match, .-match

// Poll w0 for x1 seconds and x2 nanoseconds. The raw syscall can
// change its timespec, so rebuild it on each call. Return count or
// negative errno in x0. Clobbers x1–x4, x8–x10.
    .type   wait_input, %function
wait_input:
    stp     x1, x2, [sp, #-16]!
    adr     x9, watch
    str     w0, [x9]
    mov     w10, #POLLIN
    str     w10, [x9, #4]
    mov     x0, x9
    mov     x1, #1
    mov     x2, sp
    mov     x3, #0
    mov     x4, #8
    mov     x8, #SYS_PPOLL
    svc     #0
    add     sp, sp, #16
    ret
    .size   wait_input, .-wait_input

    .section .note.GNU-stack,"",%progbits
