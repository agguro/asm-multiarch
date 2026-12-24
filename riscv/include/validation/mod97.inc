# =============================================================================
# Project:      asm-linux-maintenance
# File:         mod97.inc
# Description:  Instantiate a fixed-width decimal checksum command.
# Author:       Copyright (C) 2012 - Agguro <http://www.agguro.org>.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .macro  raw_check
    .ifdef  basics
    call    Modulo97.Check
    .else
    call    modulo97.check
    .endif
    .endm

# Supply check_number taking a0 and returning one in a1 for invalid input.
# Leave the initial stack intact and reload arguments after scanning.
    .macro  modulo_program command, purpose, length, title
    .section .rodata
.Lusage:
    .ifdef  basics
    .ascii  "\command - Copyright (C) 2012 - Agguro <http://www.agguro.org>.\n"
    .else
    .ascii  "\command 2012 - agguro <https://agguro.be>.\n"
    .endif
    .ascii  "\purpose\n"
    .ascii  "This is free software and you are free to redistribute under "
    .ascii  "<http://www.gnu.org/licenses/> conditions.\n"
    .ascii  "usage: \command n (where n = \length digit \title.)\n"
.Lusage_end:
.Lillegal:
    .ascii  "il"
.Llegal:
    .ascii  "legal number\n"
.Lverdict_end:

    .section .text
    .p2align 2
    .global _start
    .type   _start, @function
_start:
    ld      a0, 0(sp)
    li      t6, 2
    bne     a0, t6, .Lhelp
    ld      a1, 16(sp)
    li      a0, \length
    .ifdef  basics
    call    Modulo97.CheckLength
    .else
    call    modulo97.checkLength
    .endif
    bnez    a1, .Lbad
    ld      a1, 16(sp)
    .ifdef  basics
    call    Modulo97.ParseNumber
    .else
    call    modulo97.parseNumber
    .endif
    bnez    a1, .Lbad
    check_number
    bnez    a1, .Lbad
    lla     a1, .Llegal
    lla     a2, .Lverdict_end
    j       .Lprint
.Lbad:
    lla     a1, .Lillegal
    lla     a2, .Lverdict_end
    j       .Lprint
.Lhelp:
    lla     a1, .Lusage
    lla     a2, .Lusage_end
.Lprint:
    sub     a2, a2, a1
    li      a0, STDOUT
    call    write_span
    srli    a0, a0, 63              # Failed output returns one
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
    .endm

# Compare the suffix to 97 minus the adjusted prefix remainder.
# Reject 98 and 99 before rebuilding the raw-check input.
# a0 supplies the number. Clobbers a0–a5, t6, ra.
    .macro  complement_check adjustment=0
    li      a2, 100
    divu    a3, a0, a2
    remu    a4, a0, a2
    li      a1, 1
    li      t6, 98
    bgeu    a4, t6, .Ldone\@
    .if     \adjustment
    li      a5, \adjustment
    add     a3, a3, a5
    .endif
    li      a5, 97
    sub     a4, a5, a4
    mul     a0, a3, a2
    add     a0, a0, a4
    raw_check
.Ldone\@:
    .endm
