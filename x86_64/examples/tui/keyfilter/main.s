# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Agguro (archive)
# Date:         2011 (archive)
# Description:  Show input bytes as uppercase hexadecimal. Preserve the archive
#               ESC filter from the FreeBSD Developers’ Handbook, section 11.7,
#               and the subtree rolling QUIT filter with branchless conversion.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    KEY_FILTER, 1
    .equ    ESCAPE, 27
    .equ    QUIT_WORD, 0x51554954
    .equ    LETTER_GAP, 'A' - '9' - 1

    .section .rodata
prompt:
    .if ARCHIVE
    .ascii  "filter - by Agguro 2011 source:  FreeBSD Developers’ Handbook.\n"
    .ascii  "The program shows the ASCII codes of the pressed keys. ESC terminates the "
    .ascii  "program with key code or CTRL-C without.\n"
    .else
    .ascii  "KeyFilter 2026 - Pure Assembly Edition\n"
    .ascii  "Type 'QUIT' to exit.\n"
    .endif
    .ascii  "start typing >> "
    .equ    prompt_size, .-prompt

    .section .data
.Lhex:
    .ascii  "00 "

    .section .bss
    .balign 4
.Lrolling:
    .skip   4

# Macro:        consume_keys
# Input:        rsi = chunk address, rax = positive read count at aligned entry.
# Output:       Write each code, branch to read, success or restoration on error.
# Clobbers:     Caller-saved registers, flags, r13-r14. Preserve r12 for cleanup.
    .macro consume_keys
    movq    %rsi, %r13
    leaq    (%rsi, %rax), %r14          # One past the last byte in this read
.Lbyte:
    movzbl  (%r13), %edi
    .if ARCHIVE
    # Split the zero-extended byte across AH and AL, then bias both at once.
    movl    %edi, %eax
    shlq    $4, %rax
    shrb    $4, %al
    orw     $0x3030, %ax
    cmpb    $'9', %al
    jbe     .Lhigh
    addb    $LETTER_GAP, %al
.Lhigh:
    cmpb    $'9', %ah
    jbe     .Lpack
    addb    $LETTER_GAP, %ah
.Lpack:
    rorw    $8, %ax                     # Little-endian store puts high digit first
    movw    %ax, .Lhex(%rip)
    movl    $3, %edx
    cmpb    $ESCAPE, %dil
    jne     .Lemit
    decl    %edx                        # ESC ends with LF instead of a space
    .else
    # Keep the last four bytes even across read boundaries. The matching
    # T is consumed before printing, so only Q U I appear in the output.
    movl    .Lrolling(%rip), %eax
    shll    $8, %eax
    orb     %dil, %al
    movl    %eax, .Lrolling(%rip)
    cmpl    $QUIT_WORD, %eax
    je      .Lsuccess

    movb    %dil, %al
    shrb    $4, %al
    cmpb    $10, %al
    setge   %cl
    movzbl  %cl, %ecx
    imull   $LETTER_GAP, %ecx, %ecx
    addb    $'0', %al
    addb    %cl, %al
    movb    %al, .Lhex(%rip)
    movb    %dil, %al
    andb    $15, %al
    cmpb    $10, %al
    setge   %cl
    movzbl  %cl, %ecx
    imull   $LETTER_GAP, %ecx, %ecx
    addb    $'0', %al
    addb    %cl, %al
    movb    %al, .Lhex+1(%rip)
    movl    $3, %edx
    .endif
.Lemit:
    leaq    .Lhex(%rip), %rsi
    movl    $1, %edi
    call    write_span
    testq   %rax, %rax
    js      .Lrestore_error
    .if ARCHIVE
    cmpb    $ESCAPE, (%r13)
    je      .Lsuccess
    .endif
    incq    %r13
    cmpq    %r14, %r13
    jb      .Lbyte
    jmp     .Lread
    .endm

    .include "macros/key_wait.inc"
