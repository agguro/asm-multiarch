# =============================================================================
# Project:      asm-linux-maintenance
# File:         print_stringz.s
# Description:  Write a terminated string, excluding its final zero.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     print_stringz
# Input:        edi = Linux descriptor, rsi = readable NUL-terminated string.
# Output:       rax = length on success or negative errno after possible prefix.
# Clobbers:     SysV volatile registers and flags. Calls strlen and write_span.
    .global print_stringz
    .type   print_stringz, @function
print_stringz:
    .cfi_startproc
    # Retain both inputs across strlen and align rsp to 16 before the call.
    subq    $24, %rsp
    .cfi_adjust_cfa_offset 24
    movq    %rdi, (%rsp)
    movq    %rsi, 8(%rsp)
    movq    %rsi, %rdi
    call    strlen@PLT
    movq    %rax, %rdx
    movq    (%rsp), %rdi
    movq    8(%rsp), %rsi
    addq    $24, %rsp
    .cfi_adjust_cfa_offset -24
    jmp     write_span@PLT              # Return directly to the original caller
    .cfi_endproc
    .size   print_stringz, .-print_stringz

    .section .note.GNU-stack,"",@progbits
