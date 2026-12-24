// =============================================================================
// Project:      asm-linux-maintenance
// File:         mod97.inc
// Description:  Instantiate a fixed-width decimal checksum command.
// Author:       Copyright (C) 2012 - Agguro <http://www.agguro.org>.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .macro  raw_check
    .ifdef  basics
    bl      Modulo97.Check
    .else
    bl      modulo97.check
    .endif
    .endm

// Supply check_number taking x0 and setting carry for invalid input.
// Leave the initial stack intact and reload arguments after scanning.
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
    .equ    usage_len, .-.Lusage
.Lillegal:
    .ascii  "il"
.Llegal:
    .ascii  "legal number\n"
    .equ    legal_len, .-.Llegal
    .equ    illegal_len, .-.Lillegal

    .section .text
    .p2align 2
    .global _start
    .type   _start, %function
_start:
    ldr     x0, [sp]
    cmp     x0, #2
    b.ne    .Lhelp
    ldr     x1, [sp, #16]
    mov     x0, #\length
    .ifdef  basics
    bl      Modulo97.CheckLength
    .else
    bl      modulo97.checkLength
    .endif
    b.cs    .Lbad
    ldr     x1, [sp, #16]
    .ifdef  basics
    bl      Modulo97.ParseNumber
    .else
    bl      modulo97.parseNumber
    .endif
    b.cs    .Lbad
    check_number
    b.cs    .Lbad
    adr     x1, .Llegal
    mov     x2, #legal_len
    b       .Lprint
.Lbad:
    adr     x1, .Lillegal
    mov     x2, #illegal_len
    b       .Lprint
.Lhelp:
    adr     x1, .Lusage
    mov     x2, #usage_len
.Lprint:
    mov     w0, #STDOUT
    bl      write_span
    lsr     x0, x0, #63            // Failed output returns one
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
    .endm

// Compare the suffix to 97 minus the adjusted prefix remainder.
// Reject 98 and 99 before rebuilding the raw-check input.
// x0 supplies the number. Clobbers x0–x5, x30 and NZCV.
    .macro  complement_check adjustment=0
    mov     x2, #100
    udiv    x3, x0, x2
    msub    x4, x3, x2, x0
    cmp     x4, #98
    b.hs    .Ldone\@
    .if     \adjustment
    mov     x5, #(\adjustment & 65535)
    movk    x5, #(\adjustment >> 16), lsl #16
    add     x3, x3, x5
    .endif
    mov     x5, #97
    sub     x4, x5, x4
    madd    x0, x3, x2, x4
    raw_check
.Ldone\@:
    .endm
