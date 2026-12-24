# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Inspect signed word extrema in a debugger after one forward scan.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    SYS_exit, 60

    .section .data
    .balign 2
numlist:
    .short  56, 45, 36, 67, 76, 22, 89, 12, 29, 83
    .equ    list_bytes, .-numlist
minimum:
    .short  0
maximum:
    .short  0

    .section .text
    .global _start
    .type   _start, @function
_start:
    movl    $list_bytes, %ebx
scan:
    shrq    $1, %rbx                    # Count complete words
    jz      .Ldone                      # Empty list leaves both defaults zero
    leaq    numlist(%rip), %rsi
list_ready:
    cld
    movq    %rbx, %rcx
.Lrepeat:
    lodsw
    cmpq    %rbx, %rcx
    je      .Lfirst
    cmpw    maximum(%rip), %ax
    jg      .Lmaximum                   # Signed ordering, use ja for unsigned
    cmpw    minimum(%rip), %ax
    jl      .Lminimum                   # Unsigned ordering would use jb
.Lnext:
    loop    .Lrepeat
    jmp     .Ldone
.Lfirst:
    movw    %ax, minimum(%rip)          # Seed both bounds from the first word
.Lmaximum:
    movw    %ax, maximum(%rip)
    jmp     .Lnext
.Lminimum:
    movw    %ax, minimum(%rip)
    jmp     .Lnext
.Ldone:
    movw    minimum(%rip), %ax
    movw    maximum(%rip), %bx
result:
    xorl    %edi, %edi                  # Inspect ax before SYS_exit replaces it
    movl    $SYS_exit, %eax
    syscall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
