# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Source:       nasm-archive/examples/libraries/libexample.asm
# Description:  Call a static archive and inspect shared library data.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    SYS_exit, 60
    .section .data.rel.ro,"aw",@progbits
    .balign 8
.Lversion:
    .quad   versionstring1              # Loader resolves the exported object

    .section .text

# Function:     _start
# Input:        None. Writes three lines to stdout.
# Output:       Exit 0 after flushing or 1 on write or consistency failure.
# Clobbers:     Process registers and flags. No return.
    .global _start
    .type   _start, @function
_start:
    call    writestring                 # Linked from libstatic.a
    testq   %rax, %rax
    js      .Lfailed
    call    getversion@PLT
    testl   %eax, %eax
    jz      .Lfailed
    call    getversionstring1@PLT
    cmpq    .Lversion(%rip), %rax
    jne     .Lfailed
    call    getversionstring2@PLT
    testq   %rax, %rax
    jz      .Lfailed
    cmpq    .Lversion(%rip), %rax
    je      .Lfailed
    call    printversionstring1@PLT
    testl   %eax, %eax
    js      .Lfailed
    call    printversionstring2@PLT
    testl   %eax, %eax
    js      .Lfailed

    # A raw exit syscall bypasses libc. Explicitly flush buffered lines
    # even when stdout is a pipe or a file instead of a terminal.
    xorl    %edi, %edi
    call    fflush@PLT
    xorl    %edi, %edi
    testl   %eax, %eax
    setne   %dil
    jmp     .Lexit
.Lfailed:
    movl    $1, %edi
.Lexit:
    movl    $SYS_exit, %eax
    syscall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
