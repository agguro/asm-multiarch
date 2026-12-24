// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Display a synthetic CGI environment as spans or table rows.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================
// Copyright (c) 2000 G. Adam Stanislav
// All rights reserved.
//
// Redistribution and use in source and binary forms, with or without
// modification, are permitted provided that the following conditions
// are met:
// 1. Redistributions of source code must retain the above copyright
//    notice, this list of conditions and the following disclaimer.
// 2. Redistributions in binary form must reproduce the above copyright
//    notice, this list of conditions and the following disclaimer in the
//    documentation and/or other materials provided with the distribution.
//
// THIS SOFTWARE IS PROVIDED BY THE AUTHOR AND CONTRIBUTORS “AS IS” AND
// ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
// IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE
// ARE DISCLAIMED. IN NO EVENT SHALL THE AUTHOR OR CONTRIBUTORS BE LIABLE
// FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL
// DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS
// OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION)
// HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT
// LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY
// OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF
// SUCH DAMAGE.
//;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
//
// Version 1.0
//
// Started:   8-Dec-2000
// Updated:   8-Dec-2000
// Updated:  22-March-2013 to 64 bits by Agguro
// reviewed:  1-April-2020

    .include "linux.inc"
    .include "../table.inc"

    .section .rodata
    .ifdef  BASICS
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
    .p2align 2

// Process entry. Print only synthetic envp supplied by the test harness.
// x22 walks the pointer vector, x23 and x24 bound the current entry.
// Exit 1 for a returned write error. Do not use in a live environment.
    .global _start
    .type   _start, %function
_start:
    ldr     x0, [sp]
    add     x22, sp, #16
    add     x22, x22, x0, lsl #3
    emit    http
.Lnext:
    ldr     x23, [x22], #8
    cbz     x23, .Lwrap
    mov     x24, x23
.Lend:
    ldrb    w0, [x24], #1
    cbnz    w0, .Lend
    sub     x24, x24, #1
    .ifdef  BASICS
    mov     x25, x23
.Lsplit:
    cmp     x25, x24
    b.eq    .Lname
    ldrb    w0, [x25]
    cmp     w0, #'='
    b.eq    .Lname
    add     x25, x25, #1
    b       .Lsplit
.Lname:
    emit    left
    mov     x1, x23
    sub     x2, x25, x23
    mov     w0, wzr
    bl      render
    emit    middle
    add     x1, x25, #1
    cmp     x1, x24
    b.hs    .Lundefined
    sub     x2, x24, x1
    mov     w0, wzr
    bl      render
    b       .Lright
.Lundefined:
    emit    undef
.Lright:
    emit    right
    .else
    mov     x1, x23
    sub     x2, x24, x23
    mov     w0, wzr
    bl      render
    emit    span
    .endif
    b       .Lnext
.Lwrap:
    emit    wrap
    mov     x0, #0
    b       .Lexit
.Lbad:
    mov     x0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
