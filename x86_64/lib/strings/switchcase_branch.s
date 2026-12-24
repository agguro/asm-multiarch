# =============================================================================
# Project:      asm-linux-maintenance
# File:         switchcase_branch.s
# Description:
#   Toggle case with two scalar unsigned range branches.
# Architecture: x86_64 | Linux SysV ABI | baseline | AT&T Syntax
# =============================================================================

    .section .text

# Function:     switchcase_branch
# Input:        rdi = writable NUL-terminated bytes, any alignment.
# Output:       Return original pointer in rax.
# Clobbers:     rdi, rdx, rcx and arithmetic flags.
#   ASCII only, no error result. Only the prefix before NUL may change.
#   Vector paths need readable aligned blocks containing the terminator.
    .global switchcase_branch
    .type   switchcase_branch, @function
switchcase_branch:
    movq    %rdi, %rax
.Lscan:
    movb    (%rdi), %dl
    testb   %dl, %dl
    jz      .Ldone

    # Check A-Z
    movb    %dl, %ch
    subb    $'A', %ch
    cmpb    $25, %ch
    jbe     .Lflip

    # Check a-z
    movb    %dl, %ch
    subb    $'a', %ch
    cmpb    $25, %ch
    ja      .Lskip

.Lflip:
    xorb    $0x20, (%rdi)
.Lskip:
    incq    %rdi
    jmp     .Lscan
.Ldone:
    ret
    .size   switchcase_branch, .-switchcase_branch
    .section .note.GNU-stack, "", @progbits
