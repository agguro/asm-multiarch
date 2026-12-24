# =============================================================================
# Project:      asm-linux-maintenance
# File:         mod97.inc
# Description:  Instantiate a fixed-width decimal checksum command.
# Author:       Copyright (C) 2012 - Agguro <http://www.agguro.org>.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

# The basics sources capitalize each component of the library name.
    .macro  raw_check
    movq    %rax, %rdi
    .ifdef  basics
    call    Modulo97.Check
    .else
    call    modulo97.check
    .endif
    .endm

# Process entry. Supply a check_number macro consuming rax and returning
# carry set for invalid input. Keep the original stdout and status convention.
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
    .global _start
    .type   _start, @function
_start:
    cmpq    $2, (%rsp)
    jne     .Lhelp
    movq    16(%rsp), %rsi              # Leave the entry stack aligned.
    movl    $\length, %edi
    .ifdef  basics
    call    Modulo97.CheckLength
    jc      .Lbad
    call    Modulo97.ParseNumber
    .else
    call    modulo97.checkLength
    jc      .Lbad
    call    modulo97.parseNumber
    .endif
    jc      .Lbad
    check_number
    jc      .Lbad
    leaq    .Llegal(%rip), %rsi
    movl    $legal_len, %edx
    jmp     .Lprint
.Lbad:
    leaq    .Lillegal(%rip), %rsi
    movl    $illegal_len, %edx
    jmp     .Lprint
.Lhelp:
    leaq    .Lusage(%rip), %rsi
    movl    $usage_len, %edx
.Lprint:
    movl    $1, %edi
    call    write_span
    shrq    $63, %rax                   # Report failed output to the shell.
    movl    %eax, %edi
    movl    $60, %eax
    syscall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
    .endm

# Input:        rax = parsed number, optional prefix adjustment.
# Output:       CF clear if the suffix equals 97 minus the prefix remainder.
# Clobbers:     rax, rcx, rdx, rdi, r8, r9, flags.
    .macro  complement_check adjustment=0
    movl    $100, %r9d
    xorl    %edx, %edx
    divq    %r9
    .if     \adjustment
    addq    $\adjustment, %rax
    .endif
    movl    $97, %ecx
    subq    %rdx, %rcx
    jc      1f                    # Reject 98 and 99 before recombining.
    mulq    %r9
    addq    %rcx, %rax
    raw_check
1:
    .endm
