# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Fork a child per loopback connection and show its first read.
# Author:       Agguro, socket update 4/11/2014, inspired by asmutils-0.18 httpd
# License:      GNU General Public License, version 2
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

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

    .section .text
    .global _start
    .type   _start, @function
_start:
    cmpq    $2, (%rsp)
    jb      .Lfail
    movq    16(%rsp), %rdi
    cmpb    $0, (%rdi)
    je      .Lfail
    cmpw    $0x762d, (%rdi)             # -v or -version
    jne     .Lport
    cmpb    $0, 2(%rdi)
    je      .Lversion
    leaq    suffix(%rip), %rsi
    addq    $2, %rdi
    movl    $7, %ecx
    repe cmpsb
    jne     .Lfail
.Lversion:
    movl    $1, %edi
    leaq    version(%rip), %rsi
    movl    $version_len, %edx
    call    write_span
    shrq    $63, %rax
    movl    %eax, %edi
    jmp     .Lexit
.Lport:
    leaq    address(%rip), %rsi
    call    local_address
    testl   %eax, %eax
    jne     .Lfail
    xorl    %r15d, %r15d
    cmpq    $2, (%rsp)
    je      .Lsocket
    cmpq    $3, (%rsp)
    jne     .Lfail
    movq    24(%rsp), %rdi
    leaq    loop_option(%rip), %rsi
    movl    $5, %ecx
    repe cmpsb
    jne     .Lfail
    incl    %r15d
.Lsocket:
    movl    $41, %eax
    movl    $2, %edi
    movl    $1, %esi
    xorl    %edx, %edx
    syscall
    testq   %rax, %rax
    js      .Lfail
    movl    %eax, %r12d
    movl    $3, %ebx
.Lbind:
    movl    $49, %eax
    movl    %r12d, %edi
    leaq    address(%rip), %rsi
    movl    $16, %edx
    syscall
    testq   %rax, %rax
    jz      .Llisten
    cmpq    $-98, %rax                  # Retry EADDRINUSE without a busy loop.
    jne     .Lfail
    decl    %ebx
    jz      .Lfail
    movl    $35, %eax
    leaq    delay(%rip), %rdi
    xorl    %esi, %esi
    syscall
    jmp     .Lbind
.Llisten:
    movl    $50, %eax
    movl    %r12d, %edi
    movl    $8, %esi
    syscall
    testq   %rax, %rax
    js      .Lfail
    movl    %r12d, watch(%rip)
    movw    $1, watch+4(%rip)           # POLLIN
    movl    $1, %edi
    leaq    ready(%rip), %rsi
    movl    $ready_len, %edx
    call    write_span
    testq   %rax, %rax
    js      .Lfail
.Lreap:
    movl    $61, %eax                   # Drain all completed children with WNOHANG.
    movq    $-1, %rdi
    xorl    %esi, %esi
    movl    $1, %edx
    xorl    %r10d, %r10d
    syscall
    testq   %rax, %rax
    jg      .Lreap
    movl    $7, %eax                    # poll periodically even when nobody connects.
    leaq    watch(%rip), %rdi
    movl    $1, %esi
    movl    $200, %edx
    syscall
    testq   %rax, %rax
    js      .Lfail
    jz      .Lreap
    movl    $43, %eax
    movl    %r12d, %edi
    xorl    %esi, %esi
    xorl    %edx, %edx
    syscall
    testq   %rax, %rax
    js      .Lfail
    movl    %eax, %r13d
    movl    $57, %eax
    syscall
    testq   %rax, %rax
    js      .Lfail
    jz      .Lchild
    movq    %rax, %r14
    movl    $3, %eax
    movl    %r13d, %edi
    syscall
    testl   %r15d, %r15d
    jnz     .Lreap
    movq    %r14, %rdi
    call    wait_child
    testq   %rax, %rax
    js      .Lfail
    testl   %edx, %edx
    jnz     .Lfail
    jmp     .Lok

.Lchild:
    movl    $3, %eax
    movl    %r12d, %edi
    syscall
    movl    %r13d, watch(%rip)
    movl    $7, %eax
    leaq    watch(%rip), %rdi
    movl    $1, %esi
    movl    $2000, %edx
    syscall
    testq   %rax, %rax
    jle     .Lfail
    xorl    %eax, %eax
    movl    %r13d, %edi
    leaq    buffer(%rip), %rsi
    movl    $1024, %edx
    syscall
    testq   %rax, %rax
    jle     .Lfail
    movq    %rax, %rdx
    movl    $1, %edi
    call    write_span
    testq   %rax, %rax
    js      .Lfail
    movl    $1, %edi
    leaq    newline(%rip), %rsi
    movl    $1, %edx
    call    write_span
    testq   %rax, %rax
    js      .Lfail
    movl    %r13d, %edi
    leaq    reply(%rip), %rsi
    movl    $reply_len, %edx
    call    send_request
    testq   %rax, %rax
    js      .Lfail
.Lok:
    xorl    %edi, %edi
    jmp     .Lexit
.Lfail:
    movl    $2, %edi
    leaq    failure(%rip), %rsi
    movl    $failure_len, %edx
    call    write_span
    movl    $1, %edi
.Lexit:
    movl    $60, %eax
    syscall
    .size   _start, .-_start

    .section .rodata
suffix:
    .asciz  "ersion"
loop_option:
    .asciz  "loop"

    .section .note.GNU-stack,"",@progbits
