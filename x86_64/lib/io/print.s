# =============================================================================
# Project:      asm-linux-maintenance
# File:         print.s
# Description:  Adapt the historical two-register print API to write_span.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    STDOUT, 1
    .section .text

# Function:     print
# Input:        rdi = readable bytes, rsi = count through SSIZE_MAX.
# Output:       rax = full count or negative errno after a possible prefix.
# Clobbers:     SysV volatile registers and flags. Tail calls write_span.
    .global print
    .type   print, @function
print:
    .cfi_startproc
    movq    %rsi, %rdx                   # Save count before reusing rsi
    movq    %rdi, %rsi
    movl    $STDOUT, %edi
    jmp     write_span@PLT
    .cfi_endproc
    .size   print, .-print

    .section .note.GNU-stack,"",@progbits
