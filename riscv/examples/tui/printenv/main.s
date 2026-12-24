# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Print selected values or all name/value pairs from initial envp.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# Attribution:  NASM version Agguro (http://www.linuxnasm.be).
# Original version text: Copyright (C) 2011 Free Software Foundation, Inc.
# Written by David MacKenzie and Richard Mlynarik. GPLv3 or later.
# =============================================================================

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
    .asciz  "printenv (GAS RISC-V 64) 0.01\nNASM version written by agguro\n"
    .endif
.Linvalid:
    .asciz  "printenv: invalid option '"
.Lhint:
    .asciz  "'\nTry `printenv --help` for more information.\n"

    .section .data
.Ldelimiter:
    .byte   10

    .section .text
# Compare the whole current option including its terminator. A mismatch
# stops immediately so even a short argument stays within bounds.
    .macro  option label, action
    ld      t0, 0(s1)
    lla     t1, \label
.Lmatch\@:
    lbu     t2, 0(t0)
    addi    t0, t0, 1
    lbu     t3, 0(t1)
    addi    t1, t1, 1
    bne     t2, t3, .Ldifferent\@
    bnez    t2, .Lmatch\@
    j       \action
.Ldifferent\@:
    .endm

# Emit a1 through the selected historical interface. Both return negative
# errno on failure, but only print_stringz returns a count on success.
    .macro  emit fd
    li      a0, \fd
    .if     ARCHIVE
    call    write_string_bytes
    .else
    call    print_stringz
    .endif
    bltz    a0, .Lerror
    .endm

    .p2align 2
# Linux initial argv and envp. Preserve the argument cursor in s1 and
# environment base in s2. Accumulate missing names in s3. Exit 2 for
# bad options or output failure, 1 for missing names, otherwise 0.
    .global _start
    .type   _start, @function
_start:
    ld      t0, 0(sp)
    addi    s1, sp, 16
    slli    t1, t0, 3
    add     s2, s1, t1
    li      s3, 0
    beqz    t0, .Lall
.Loptions:
    ld      a1, 0(s1)
    beqz    a1, .Lall
    lbu     t0, 0(a1)
    li      t6, '-'
    bne     t0, t6, .Llookup
    option  .Lshort, .Lzero
    option  .Lnull, .Lzero
    option  .Lhelp, .Lshow_help
    option  .Lversion, .Lshow_version
    option  .Lend, .Lstop_options
    lla     a1, .Linvalid
    emit    STDERR
    ld      a1, 0(s1)
    emit    STDERR
    lla     a1, .Lhint
    emit    STDERR
    j       .Lerror
.Lzero:
    lla     t0, .Ldelimiter
    sb      zero, 0(t0)
    addi    s1, s1, 8
    j       .Loptions
.Lstop_options:
    addi    s1, s1, 8
    ld      t0, 0(s1)
    bnez    t0, .Llookup
.Lall:
    mv      s4, s2
.Lpair:
    ld      a1, 0(s4)
    addi    s4, s4, 8
    beqz    a1, .Lexit
    emit    STDOUT
    call    delimiter
    bltz    a0, .Lerror
    j       .Lpair

.Llookup:
    ld      s5, 0(s1)
    .if     ARCHIVE
    li      s6, 0
.Llength:
    add     t0, s5, s6
    lbu     t0, 0(t0)
    beqz    t0, .Lvalidate
    addi    s6, s6, 1
    j       .Llength
    .else
    mv      a0, s5
    call    strlen
    mv      s6, a0
    .endif
.Lvalidate:
    beqz    s6, .Lmissing
    mv      t0, s6
.Lseparator:
    addi    t0, t0, -1
    add     t1, s5, t0
    lbu     t1, 0(t1)
    li      t6, '='
    beq     t1, t6, .Lmissing
    bnez    t0, .Lseparator
    mv      s4, s2
.Lsearch:
    ld      a1, 0(s4)
    addi    s4, s4, 8
    beqz    a1, .Lmissing
    li      t0, 0
.Lcompare:
    add     t1, s5, t0
    lbu     t1, 0(t1)
    lbu     t2, 0(a1)
    addi    a1, a1, 1
    bne     t1, t2, .Lsearch
    addi    t0, t0, 1
    bltu    t0, s6, .Lcompare
    lbu     t1, 0(a1)
    addi    a1, a1, 1               # Require the separator after NAME
    li      t6, '='
    bne     t1, t6, .Lsearch
    emit    STDOUT
    call    delimiter
    bltz    a0, .Lerror
    j       .Lnext
.Lmissing:
    li      s3, 1
.Lnext:
    addi    s1, s1, 8
    ld      t0, 0(s1)
    bnez    t0, .Llookup
    j       .Lexit
.Lshow_help:
    lla     a1, .Lusage
    j       .Lshow
.Lshow_version:
    lla     a1, .Lbanner
.Lshow:
    emit    STDOUT
    j       .Lexit
.Lerror:
    li      s3, 2
.Lexit:
    mv      a0, s3
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

# Write one byte even when the delimiter is zero. Return write_span
# status in a0 and clobber only volatile registers.
    .type   delimiter, @function
delimiter:
    li      a0, STDOUT
    lla     a1, .Ldelimiter
    li      a2, 1
    tail    write_span
    .size   delimiter, .-delimiter

    .section .note.GNU-stack,"",@progbits
