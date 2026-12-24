# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Display a synthetic CGI environment as spans or table rows.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================
# Copyright (c) 2000 G. Adam Stanislav
# All rights reserved.
#
# Redistribution and use in source and binary forms, with or without
# modification, are permitted provided that the following conditions
# are met:
# 1. Redistributions of source code must retain the above copyright
#    notice, this list of conditions and the following disclaimer.
# 2. Redistributions in binary form must reproduce the above copyright
#    notice, this list of conditions and the following disclaimer in the
#    documentation and/or other materials provided with the distribution.
#
# THIS SOFTWARE IS PROVIDED BY THE AUTHOR AND CONTRIBUTORS “AS IS” AND
# ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
# IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE
# ARE DISCLAIMED. IN NO EVENT SHALL THE AUTHOR OR CONTRIBUTORS BE LIABLE
# FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL
# DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS
# OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION)
# HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT
# LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY
# OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF
# SUCH DAMAGE.
#;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
#
# Version 1.0
#
# Started:   8-Dec-2000
# Updated:   8-Dec-2000
# Updated:  22-March-2013 to 64 bits by Agguro
# reviewed:  1-April-2020

    .include "../table.inc"
    .equ    SYS_exit, 60

    .section .rodata
    .ifdef  basics
http:
    .ascii  "Content-type: text/html\n\n"
    .ascii  "<?xml version=\"1.0\" encoding=\"UTF-8\" />\n"
    .ascii  "<!DOCTYPE html public '-//W3C/DTD XHTML Strict//EN' 'DTD/xhtml1-strict.dtd' />\n"
    .ascii  "<html xmlns=\"http://www.w3.org/1999/xhtml\" xml.lang=\"en\" lang=\"en\">\n"
    .ascii  "<head>\n"
    .ascii  "<title>Web Environment</title>"
    .ascii  "<meta name=\"author\" content=\"G. Adam Stanislav\" />\n"
    .ascii  "<link type=\"text/css\" href=\"/css/template.css\" rel=\"stylesheet\" />"
    .ascii  "</head>\n"
    .ascii  "<body>\n"
    .ascii  "<div class=\"webvars\">\n"
    .ascii  "<h1>Web Environment</h1>\n"
    .ascii  "<p>The following <b>environment variables</b> are defined on this web server:</p>\n"
    .ascii  "<table align=\"center\" width=\"100%\" border=\"0\" cellpadding=\"5\" cellspacing=\"0\" class=\"webvars\">\n"
    .equ    http_len, .-http
left:
    .ascii  "<tr>\n<td class=\"name\"><tt>"
    .equ    left_len, .-left
middle:
    .ascii  "</tt></td>\n<td class=\"value\"><tt><b>"
    .equ    middle_len, .-middle
undef:
    .ascii  "<i>(undefined)</i>"
    .equ    undef_len, .-undef
right:
    .ascii  "</b></tt></td>\n</tr>\n"
    .equ    right_len, .-right
wrap:
    .ascii  "</table>\n</div>\n</body>\n</html>\n\n"
    .equ    wrap_len, .-wrap
    .else
http:
    .ascii  "Content-type: text/html\n\n<html><head><title>Webvars</title></head><body><span>"
    .equ    http_len, .-http
span:
    .ascii  "</span><br /><span>"
    .equ    span_len, .-span
wrap:
    .ascii  "</span></body></html>"
    .equ    wrap_len, .-wrap
    .endif

    .section .text
    .global _start
    .type   _start, @function
_start:
    movq    (%rsp), %rax
    leaq    16(%rsp,%rax,8), %r15       # Skip argc, argv and its null sentinel
    cld
    emit    http
.Lnext:
    movq    (%r15), %rsi
    addq    $8, %r15
    testq   %rsi, %rsi
    jz      .Lwrap

    # Find the NUL first. Linux permits entries without an equals sign.
    movq    %rsi, %rdi
    movq    $-1, %rcx
    xorl    %eax, %eax
    repne scasb
    notq    %rcx
    decq    %rcx
    movq    %rcx, %rdx
    .ifdef  basics
    movq    %rsi, %rdi
    movb    $'=', %al
    testq   %rcx, %rcx
    jz      .Lname
    repne scasb
    jne     .Lname
    subq    %rcx, %rdx
    decq    %rdx                        # Exclude the delimiter from the name
.Lname:
    movq    %rdi, %r12
    movq    %rcx, %r13
    movq    %rsi, %r14
    movq    %rdx, %rbx
    emit    left
    movq    %r14, %rsi
    movq    %rbx, %rdx
    xorl    %edi, %edi
    call    render
    emit    middle
    testq   %r13, %r13
    jz      .Lundefined
    movq    %r12, %rsi
    movq    %r13, %rdx
    xorl    %edi, %edi
    call    render
    jmp     .Lright
.Lundefined:
    emit    undef
.Lright:
    emit    right
    .else
    xorl    %edi, %edi
    call    render
    emit    span
    .endif
    jmp     .Lnext
.Lwrap:
    emit    wrap
    xorl    %edi, %edi
    jmp     .Lexit
.Lbad:
    movl    $1, %edi
.Lexit:
    movl    $SYS_exit, %eax
    syscall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
