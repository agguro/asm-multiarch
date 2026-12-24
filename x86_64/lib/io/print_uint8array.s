# =============================================================================
# Project:      asm-linux-maintenance
# File:         print_uint8array.s
# Description:  Write padded unsigned byte values with optional line wrapping.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    EOVERFLOW, 75
    .section .text

# Function:     print_uint8array
# Input:        edi = descriptor, rsi = readable bytes, rdx = count,
#               rcx = items per line (zero disables all line endings).
# Output:       rax = zero or negative errno. A prefix may have been written.
# Clobbers:     SysV volatile registers and flags. Calls u64toa and write_span.
    .global print_uint8array
    .type   print_uint8array, @function
print_uint8array:
    .cfi_startproc
    # Five saved registers align the stack. The local span holds a leading
    # pad, right-aligned digits, trailing space and optional newline.
    pushq   %rbx
    .cfi_adjust_cfa_offset 8
    .cfi_offset %rbx, -16
    pushq   %r12
    .cfi_adjust_cfa_offset 8
    .cfi_offset %r12, -24
    pushq   %r13
    .cfi_adjust_cfa_offset 8
    .cfi_offset %r13, -32
    pushq   %r14
    .cfi_adjust_cfa_offset 8
    .cfi_offset %r14, -40
    pushq   %r15
    .cfi_adjust_cfa_offset 8
    .cfi_offset %r15, -48
    subq    $16, %rsp
    .cfi_adjust_cfa_offset 16
    movl    %edi, %r12d
    movq    %rsi, %r13
    movq    %rdx, %r14
    movq    %rcx, %r15
    xorl    %ebx, %ebx
    testq   %r14, %r14
    jz      .Ldone

.Litem:
    movzbl  (%r13), %edi                # Values 128..255 are unsigned
    movq    %rsp, %rsi
    movl    $14, %edx                   # Leave two bytes for separators
    call    u64toa@PLT
    testq   %rax, %rax
    jnz     .Loverflow
    cmpq    $1, %rdx
    jne     .Lspace
    decq    %rsi
    movb    $32, (%rsi)
    incq    %rdx
.Lspace:
    movb    $32, 14(%rsp)
    incq    %rdx
    decq    %r14
    testq   %r15, %r15
    jz      .Lemit
    incq    %rbx
    cmpq    %r15, %rbx
    je      .Lnewline
    testq   %r14, %r14
    jnz     .Lemit
.Lnewline:
    movb    $10, 15(%rsp)               # Finish a full or final partial line
    incq    %rdx
    xorl    %ebx, %ebx
.Lemit:
    movl    %r12d, %edi
    call    write_span@PLT
    testq   %rax, %rax
    js      .Lreturn
    incq    %r13
    testq   %r14, %r14
    jnz     .Litem
.Ldone:
    xorl    %eax, %eax
    jmp     .Lreturn
.Loverflow:
    movq    $-EOVERFLOW, %rax
.Lreturn:
    addq    $16, %rsp
    .cfi_adjust_cfa_offset -16
    popq    %r15
    .cfi_restore %r15
    .cfi_adjust_cfa_offset -8
    popq    %r14
    .cfi_restore %r14
    .cfi_adjust_cfa_offset -8
    popq    %r13
    .cfi_restore %r13
    .cfi_adjust_cfa_offset -8
    popq    %r12
    .cfi_restore %r12
    .cfi_adjust_cfa_offset -8
    popq    %rbx
    .cfi_restore %rbx
    .cfi_adjust_cfa_offset -8
    ret
    .cfi_endproc
    .size   print_uint8array, .-print_uint8array

    .section .note.GNU-stack,"",@progbits
