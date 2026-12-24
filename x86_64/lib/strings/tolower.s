# =============================================================================
# Project:      asm-linux-maintenance
# File:         tolower.s
# Description:
#   Lowercase ASCII letters using the archived LODSB/STOSB loop.
# Architecture: x86_64 | Linux SysV ABI | baseline | AT&T Syntax
# =============================================================================

    .section .text

# Function:     tolower
# Input:        rdi = writable NUL-terminated bytes, any alignment.
# Output:       Preserve rax, rsi and rdi (historical procedure).
# Clobbers:     DF (cleared) and arithmetic flags.
#   ASCII only, no error result. Only the prefix before NUL may change.
#   Vector paths need readable aligned blocks containing the terminator.
    .global tolower
    .type   tolower, @function
tolower:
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
    cmpb    $'A', %al
    jb      .Lskip
    cmpb    $'Z', %al
    ja      .Lskip
.Lchange:
    orb     $0x20, %al
.Lskip:
    stosb
    jmp     .Lrepeat
.Ldone:
    popq    %rax
    popq    %rsi
    popq    %rdi
    ret
    .size   tolower, .-tolower
    .section .note.GNU-stack, "", @progbits
