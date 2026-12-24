# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Fork a child per loopback connection and show its first read.
# Author:       Agguro, socket update 4/11/2014, inspired by asmutils-0.18 httpd
# License:      GNU General Public License, version 2
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .rodata
version:
    .ascii  "demo httpserver v0.1 (by Agguro)\n"
    .ascii  "inspir(at)ed by asmutils(c) (see:http://asm.sourceforge.net/asmutils.html)\n"
    .ascii  "license: GNU General Public License, version 2\n"
    .ascii  "(https://www.gnu.org/licenses/old-licenses/gpl-2.0-standalone.html)\n"
version_end:
ready:
    .ascii  "starting...\nserver is listening"
newline:
    .byte   10
ready_end:
failure:
    .ascii  "httpserver error\n"
failure_end:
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
reply_end:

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
# Supply a loopback port and optionally "loop", or a version option.
# s1 listener, s2 accepted fd, s3 loop flag, s4 retries or PID.
# Child and parent have separate descriptor tables and address spaces.
    .global _start
    .type   _start, @function
_start:
    ld      t0, 0(sp)
    li      t6, 2
    bltu    t0, t6, .Lfail
    ld      a0, 16(sp)
    lbu     t0, 0(a0)
    li      t6, '-'
    bne     t0, t6, .Lport
    lbu     t0, 1(a0)
    li      t6, 'v'
    bne     t0, t6, .Lfail
    addi    a0, a0, 2
    lbu     t0, 0(a0)
    beqz    t0, .Lversion
    lla     a1, suffix
    call    match
    bne     a2, a3, .Lfail
.Lversion:
    li      a0, STDOUT
    lla     a1, version
    lla     a2, version_end
    sub     a2, a2, a1
    call    write_span
    srli    a0, a0, 63
    j       .Lexit
.Lport:
    lla     a1, address
    call    local_address
    bnez    a0, .Lfail
    li      s3, 0
    ld      t0, 0(sp)
    li      t6, 2
    beq     t0, t6, .Lsocket
    li      t6, 3
    bne     t0, t6, .Lfail
    ld      a0, 24(sp)
    lla     a1, loop_option
    call    match
    bne     a2, a3, .Lfail
    li      s3, 1
.Lsocket:
    li      a0, AF_INET
    li      a1, SOCK_STREAM
    li      a2, 0
    li      a7, SYS_SOCKET
    ecall
    bltz    a0, .Lfail
    mv      s1, a0
    li      s4, 3
.Lbind:
    mv      a0, s1
    lla     a1, address
    li      a2, SIN_SIZE
    li      a7, SYS_BIND
    ecall
    beqz    a0, .Llisten
    li      t6, -98
    bne     a0, t6, .Lfail
    addi    s4, s4, -1
    beq     s4, zero, .Lfail
    lla     a0, delay
    li      a1, 0
    li      a7, SYS_NANOSLEEP
    ecall
    j       .Lbind
.Llisten:
    mv      a0, s1
    li      a1, 8
    li      a7, SYS_LISTEN
    ecall
    bnez    a0, .Lfail
    li      a0, STDOUT
    lla     a1, ready
    lla     a2, ready_end
    sub     a2, a2, a1
    call    write_span
    bltz    a0, .Lfail
.Lreap:
    li      a0, -1
    li      a1, 0
    li      a2, WNOHANG
    li      a3, 0
    li      a7, SYS_WAIT4
    ecall
    bgt     a0, zero, .Lreap
    mv      a0, s1
    li      a1, 0
    li      a2, 200000000
    call    wait_input
    li      t6, -EINTR
    beq     a0, t6, .Lreap
    bltz    a0, .Lfail
    beqz    a0, .Lreap
    mv      a0, s1
    li      a1, 0
    li      a2, 0
    li      a7, SYS_ACCEPT
    ecall
    bltz    a0, .Lfail
    mv      s2, a0
# SIGCHLD alone implements fork semantics on Linux RISC-V 64.
    li      a0, SIGCHLD
    li      a1, 0
    li      a2, 0
    li      a3, 0
    li      a4, 0
    li      a7, SYS_CLONE
    ecall
    bltz    a0, .Lfail
    beqz    a0, .Lchild
    mv      s4, a0
    mv      a0, s2
    li      a7, SYS_CLOSE
    ecall
    bnez    s3, .Lreap
    mv      a0, s4
    call    wait_child
    bltz    a0, .Lfail
    bnez    a1, .Lfail
    j       .Lok
.Lchild:
    mv      a0, s1
    li      a7, SYS_CLOSE
    ecall
    mv      a0, s2
    li      a1, 2
    li      a2, 0
    call    wait_input
    ble     a0, zero, .Lfail
    mv      a0, s2
    lla     a1, buffer
    li      a2, 1024
    li      a7, SYS_READ
    ecall
    ble     a0, zero, .Lfail
    mv      a2, a0
    lla     a1, buffer
    li      a0, STDOUT
    call    write_span
    bltz    a0, .Lfail
    li      a0, STDOUT
    lla     a1, newline
    li      a2, 1
    call    write_span
    bltz    a0, .Lfail
    mv      a0, s2
    lla     a1, reply
    lla     a2, reply_end
    sub     a2, a2, a1
    call    send_request
    bnez    a0, .Lfail
.Lok:
    li      a0, 0
    j       .Lexit
.Lfail:
    li      a0, 2
    lla     a1, failure
    lla     a2, failure_end
    sub     a2, a2, a1
    call    write_span
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

# Advance a0 and a1 to the byte after the first mismatch or NUL.
# Compare the final bytes in a2 and a3 for equality.
    .type   match, @function
match:
    lbu     a2, 0(a0)
    addi    a0, a0, 1
    lbu     a3, 0(a1)
    addi    a1, a1, 1
    bne     a2, a3, .Lreturn
    bnez    a2, match
.Lreturn:
    ret
    .size   match, .-match

# Poll a0 for a1 seconds and a2 nanoseconds. The raw syscall can
# change its timespec, so rebuild it on each call. Return count or
# negative errno in a0. Clobbers a1–a4, a7, t0 and t1.
    .type   wait_input, @function
wait_input:
    addi    sp, sp, -16
    sd      a1, 0(sp)
    sd      a2, 8(sp)
    lla     t0, watch
    sw      a0, 0(t0)
    li      t1, POLLIN
    sw      t1, 4(t0)
    mv      a0, t0
    li      a1, 1
    mv      a2, sp
    li      a3, 0
    li      a4, 8
    li      a7, SYS_PPOLL
    ecall
    addi    sp, sp, 16
    ret
    .size   wait_input, .-wait_input

    .section .note.GNU-stack,"",@progbits
