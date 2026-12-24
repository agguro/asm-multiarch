# =============================================================================
# Project:      asm-linux-maintenance
# File:         toupper.s
# Description:
#   Uppercase ASCII letters using the archived LODSB/STOSB loop.
# Architecture: x86_64 | Linux SysV ABI | baseline | AT&T Syntax
# =============================================================================

    .section .text

# Function:     toupper
# Input:        rdi = writable NUL-terminated bytes, any alignment.
# Output:       Preserve rax, rsi and rdi (historical procedure).
# Clobbers:     DF (cleared) and arithmetic flags.
#   ASCII only, no error result. Only the prefix before NUL may change.
#   Vector paths need readable aligned blocks containing the terminator.
    .global toupper
    .type   toupper, @function
toupper:
    pushq   %rdi
    pushq   %rsi
    pushq   %rax
    movq    %rdi, %rsi
    # LODSB and STOSB advance separate cursors; copy nonletters too.
    cld
.Lrepeat:
    lodsb
    andb    %al, %al
    jz      .Ldone
    cmpb    $'a', %al
    jb      .Lskip
    cmpb    $'z', %al
    ja      .Lskip
.Lchange:
    andb    $0xDF, %al
.Lskip:
    stosb
    jmp     .Lrepeat
.Ldone:
    popq    %rax
    popq    %rsi
    popq    %rdi
    ret
    .size   toupper, .-toupper
    .section .note.GNU-stack, "", @progbits
