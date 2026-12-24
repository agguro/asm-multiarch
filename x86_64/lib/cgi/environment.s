# =============================================================================
# Project:      asm-linux-maintenance
# File:         environment.s
# Description:  Find a CGI variable without changing the environment or stack.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     cgi_lookup
# Input:        rdi = envp, rsi = key including '=', rdx = nonzero key length.
# Output:       rax = value pointer or NULL. Stop at the first exact key.
# Clobbers:     rcx, rdi, rsi, r8, r9, flags.
    .global cgi_lookup
    .type   cgi_lookup, @function
cgi_lookup:
    movq    %rdi, %r8
    movq    %rsi, %r9
.Lnext:
    movq    (%r8), %rax
    testq   %rax, %rax
    jz      .Ldone
    addq    $8, %r8
    movq    %rax, %rdi
    movq    %r9, %rsi
    movq    %rdx, %rcx
    repe cmpsb
    jne     .Lnext
    movq    %rdi, %rax
.Ldone:
    ret
    .size   cgi_lookup, .-cgi_lookup

    .section .note.GNU-stack,"",@progbits
