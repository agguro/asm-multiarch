// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Print selected values or all name/value pairs from initial envp.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// Attribution:  NASM version Agguro (http://www.linuxnasm.be).
// Original version text: Copyright (C) 2011 Free Software Foundation, Inc.
// Written by David MacKenzie and Richard Mlynarik. GPLv3 or later.
// =============================================================================

    .include "linux.inc"
    .equ    STDERR, 2

    .section .rodata
.Lshort:
    .asciz  "-0"
.Lnull:
    .asciz  "--null"
.Lhelp:
    .asciz  "--help"
.Lversion:
    .asciz  "--version"
.Lend:
    .asciz  "--"
.Lusage:
    .ascii  "Usage: ./printenv [OPTION]... [VARIABLE]...\n"
    .ascii  "Print the values of the specified environment VARIABLE(s).\n"
    .if     ARCHIVE
    .ascii  "If no VARIABLE is specified, print name and value pairs for them all.\n\n"
    .ascii  "-0, --null     end each output line with 0 byte rather than newline\n"
    .ascii  "    --help     display this help and exit\n"
    .asciz  "    --version  output version information and exit\n"
    .else
    .ascii  "\n-0, --null      end each output line with 0 byte rather than newline\n"
    .ascii  "    --help      display this help and exit\n"
    .asciz  "    --version   output version information and exit\n"
    .endif
.Lbanner:
    .if     ARCHIVE
    .ascii  "printenv (NASM http://www.nasm.us) 0.01\n"
    .ascii  "Copyright (C) 2011 Free Software Foundation, Inc.\n"
    .ascii  "License GPLv3+: GNU GPL version 3 or later <http://gnu.org/licenses/gpl.html>.\n"
    .ascii  "This is free software: you are free to change and redistribute it.\n"
    .ascii  "There is NO WARRANTY, to the extent permitted by law.\n\n"
    .ascii  "Written by David MacKenzie and Richard Mlynarik.\n"
    .asciz  "NASM version written by Agguro (http://www.linuxnasm.be).\n"
    .else
    .asciz  "printenv (GAS AArch64) 0.01\nNASM version written by agguro\n"
    .endif
.Linvalid:
    .asciz  "printenv: invalid option '"
.Lhint:
    .asciz  "'\nTry `printenv --help` for more information.\n"

    .section .data
.Ldelimiter:
    .byte   10

    .section .text
// Compare the whole current option including its terminator. A mismatch
// stops immediately so even a short argument stays within bounds.
    .macro  option label, action
    ldr     x9, [x19]
    adr     x10, \label
.Lmatch\@:
    ldrb    w11, [x9], #1
    ldrb    w12, [x10], #1
    cmp     w11, w12
    b.ne    .Ldifferent\@
    cbnz    w11, .Lmatch\@
    b       \action
.Ldifferent\@:
    .endm

// Emit x1 through the selected historical interface. Both return negative
// errno on failure, but only print_stringz returns a count on success.
    .macro  emit fd
    mov     w0, #\fd
    .if     ARCHIVE
    bl      write_string_bytes
    .else
    bl      print_stringz
    .endif
    tbnz    x0, #63, .Lerror
    .endm

    .p2align 2
// Linux initial argv and envp. Preserve the argument cursor in x19 and
// environment base in x20. Accumulate missing names in w21. Exit 2 for
// bad options or output failure, 1 for missing names, otherwise 0.
    .global _start
    .type   _start, %function
_start:
    ldr     x9, [sp]
    add     x19, sp, #16
    add     x20, x19, x9, lsl #3
    mov     w21, #0
    cbz     x9, .Lall
.Loptions:
    ldr     x1, [x19]
    cbz     x1, .Lall
    ldrb    w9, [x1]
    cmp     w9, #'-'
    b.ne    .Llookup
    option  .Lshort, .Lzero
    option  .Lnull, .Lzero
    option  .Lhelp, .Lshow_help
    option  .Lversion, .Lshow_version
    option  .Lend, .Lstop_options
    adr     x1, .Linvalid
    emit    STDERR
    ldr     x1, [x19]
    emit    STDERR
    adr     x1, .Lhint
    emit    STDERR
    b       .Lerror
.Lzero:
    adr     x9, .Ldelimiter
    strb    wzr, [x9]
    add     x19, x19, #8
    b       .Loptions
.Lstop_options:
    ldr     x9, [x19, #8]!
    cbnz    x9, .Llookup
.Lall:
    mov     x22, x20
.Lpair:
    ldr     x1, [x22], #8
    cbz     x1, .Lexit
    emit    STDOUT
    bl      delimiter
    tbnz    x0, #63, .Lerror
    b       .Lpair

.Llookup:
    ldr     x23, [x19]
    .if     ARCHIVE
    mov     x24, #0
.Llength:
    ldrb    w9, [x23, x24]
    cbz     w9, .Lvalidate
    add     x24, x24, #1
    b       .Llength
    .else
    mov     x0, x23
    bl      strlen
    mov     x24, x0
    .endif
.Lvalidate:
    cbz     x24, .Lmissing
    mov     x9, x24
.Lseparator:
    sub     x9, x9, #1
    ldrb    w10, [x23, x9]
    cmp     w10, #'='
    b.eq    .Lmissing
    cbnz    x9, .Lseparator
    mov     x22, x20
.Lsearch:
    ldr     x1, [x22], #8
    cbz     x1, .Lmissing
    mov     x9, #0
.Lcompare:
    ldrb    w10, [x23, x9]
    ldrb    w11, [x1], #1
    cmp     w10, w11
    b.ne    .Lsearch
    add     x9, x9, #1
    cmp     x9, x24
    b.lo    .Lcompare
    ldrb    w10, [x1], #1           // Require the separator after NAME
    cmp     w10, #'='
    b.ne    .Lsearch
    emit    STDOUT
    bl      delimiter
    tbnz    x0, #63, .Lerror
    b       .Lnext
.Lmissing:
    mov     w21, #1
.Lnext:
    ldr     x9, [x19, #8]!
    cbnz    x9, .Llookup
    b       .Lexit
.Lshow_help:
    adr     x1, .Lusage
    b       .Lshow
.Lshow_version:
    adr     x1, .Lbanner
.Lshow:
    emit    STDOUT
    b       .Lexit
.Lerror:
    mov     w21, #2
.Lexit:
    mov     w0, w21
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

// Write one byte even when the delimiter is zero. Return write_span
// status in x0 and clobber only volatile registers.
    .type   delimiter, %function
delimiter:
    mov     w0, #STDOUT
    adr     x1, .Ldelimiter
    mov     x2, #1
    b       write_span
    .size   delimiter, .-delimiter

    .section .note.GNU-stack,"",%progbits
