# =============================================================================
# Project:      asm-linux-maintenance
# File:         write_string_bytes.s
# Description:  Traverse a NUL-terminated string with LODSB and one-byte writes.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     write_string_bytes
# Input:        edi = descriptor, rsi = readable zero-terminated bytes.
# Output:       rax = zero or negative errno, possibly after partial output.
# Clobbers:     Volatile registers and flags. DF cleared. Calls write_span.
    .global write_string_bytes
    .type   write_string_bytes, @function
write_string_bytes:
    .cfi_startproc
    subq    $24, %rsp
    .cfi_adjust_cfa_offset 24
    movl    %edi, (%rsp)
    cld
.Lbyte:
    xorl    %eax, %eax
    lodsb
    testb   %al, %al
    jz      .Lreturn
    movq    %rsi, 8(%rsp)               # Preserve the next-byte cursor
    decq    %rsi
    movl    (%rsp), %edi
    movl    $1, %edx
    call    write_span@PLT
    movq    8(%rsp), %rsi
    testq   %rax, %rax
    jns     .Lbyte
.Lreturn:
    addq    $24, %rsp
    .cfi_adjust_cfa_offset -24
    ret
    .cfi_endproc
    .size   write_string_bytes, .-write_string_bytes

    .section .note.GNU-stack,"",@progbits
