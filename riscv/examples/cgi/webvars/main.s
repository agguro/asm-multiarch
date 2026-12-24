# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Display a synthetic CGI environment as spans or table rows.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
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
http_stop:
left:
    .ascii  "<tr>\n<td class=\"name\"><tt>"
left_stop:
middle:
    .ascii  "</tt></td>\n<td class=\"value\"><tt><b>"
middle_stop:
undef:
    .ascii  "<i>(undefined)</i>"
undef_stop:
right:
    .ascii  "</b></tt></td>\n</tr>\n"
right_stop:
wrap:
    .ascii  "</table>\n</div>\n</body>\n</html>\n\n"
wrap_stop:
    .else
http:
    .ascii  "Content-type: text/html\n\n<html><head><title>Webvars</title></head><body><span>"
http_stop:
span:
    .ascii  "</span><br /><span>"
span_stop:
wrap:
    .ascii  "</span></body></html>"
wrap_stop:
    .endif

    .section .text
    .p2align 2

# Process entry. Print only synthetic envp supplied by the test harness.
# s4 walks the pointer vector, s5 and s6 bound the current entry.
# Exit 1 for a returned write error. Do not use in a live environment.
    .global _start
    .type   _start, @function
_start:
    ld      a0, 0(sp)
    addi    s4, sp, 16
    slli    a0, a0, 3
    add     s4, s4, a0
    emit    http
.Lnext:
    ld      s5, 0(s4)
    addi    s4, s4, 8
    beqz    s5, .Lwrap
    mv      s6, s5
.Lend:
    lbu     a0, 0(s6)
    addi    s6, s6, 1
    bnez    a0, .Lend
    addi    s6, s6, -1
    .ifdef  BASICS
    mv      s7, s5
.Lsplit:
    beq     s7, s6, .Lname
    lbu     a0, 0(s7)
    li      t6, '='
    beq     a0, t6, .Lname
    addi    s7, s7, 1
    j       .Lsplit
.Lname:
    emit    left
    mv      a1, s5
    sub     a2, s7, s5
    mv      a0, zero
    call    render
    emit    middle
    addi    a1, s7, 1
    bgeu    a1, s6, .Lundefined
    sub     a2, s6, a1
    mv      a0, zero
    call    render
    j       .Lright
.Lundefined:
    emit    undef
.Lright:
    emit    right
    .else
    mv      a1, s5
    sub     a2, s6, s5
    mv      a0, zero
    call    render
    emit    span
    .endif
    j       .Lnext
.Lwrap:
    emit    wrap
    li      a0, 0
    j       .Lexit
.Lbad:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
