# =============================================================================
# Project:      asm-linux-maintenance
# File:         probe.s
# Description:  Capture carry and input registers immediately after a library call.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text
# Function:     probe
# Input:        rdi, rsi = arguments, rdx = routine, rcx = four qwords.
# Output:       Store carry, rdi, rsi and the rbx preservation marker. Return rax.
# Clobbers:     Volatile registers and flags.
    .global probe
    .type   probe, @function
probe:
    pushq   %rbx
    pushq   %r12
    pushq   %r13
    movq    %rcx, %r12
    movl    $12345, %ebx
    call    *%rdx
    setc    (%r12)
    movq    %rdi, 8(%r12)
    movq    %rsi, 16(%r12)
    movq    %rbx, 24(%r12)
    popq    %r13
    popq    %r12
    popq    %rbx
    ret
    .size   probe, .-probe

# Pull the module from the static archive for a second pass.
    .global archived
    .type   archived, @function
archived:
    jmp     modulo97.calculate@PLT
    .size   archived, .-archived

    .section .note.GNU-stack,"",@progbits
