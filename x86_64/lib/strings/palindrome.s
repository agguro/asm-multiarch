# =============================================================================
# Project:      asm-linux-maintenance
# File:         palindrome.s
# Description:  Return the historical carry predicate for a byte palindrome.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     palindrome_check
# Input:        rdi = readable NUL-terminated string.
# Output:       CF clear for a palindrome; set on mismatch. Case sensitive.
# Clobbers:     Volatile registers except rdi and rsi, flags. Calls strlen.
    .global palindrome_check
    .type   palindrome_check, @function
palindrome_check:
    .cfi_startproc
    subq    $24, %rsp
    .cfi_adjust_cfa_offset 24
    movq    %rdi, (%rsp)
    movq    %rsi, 8(%rsp)
    call    strlen@PLT
    movq    (%rsp), %rdi
    movq    8(%rsp), %rsi
    addq    $24, %rsp
    .cfi_adjust_cfa_offset -24
    movq    %rdi, %r8
    leaq    (%rdi,%rax), %r9
    movq    %rax, %rcx
    shrq    $1, %rcx                     # Only complete pairs need checking
    jz      .Lequal
.Lpair:
    decq    %r9
    movb    (%r8), %al
    cmpb    (%r9), %al
    jne     .Ldifferent
    incq    %r8
    loop    .Lpair
.Lequal:
    clc
    ret
.Ldifferent:
    stc
    ret
    .cfi_endproc
    .size   palindrome_check, .-palindrome_check

# Function:     Palindrome.check
# Input:        rsi = readable NUL-terminated string (archive convention).
# Output:       CF clear for a palindrome; set on mismatch.
# Clobbers:     Flags except DF. Preserves integer registers; no external calls.
    .global Palindrome.check
    .type   Palindrome.check, @function
Palindrome.check:
    .cfi_startproc
    .irp    reg, rax, rcx, rdi, rsi
    pushq   %\reg
    .cfi_adjust_cfa_offset 8
    .cfi_rel_offset %\reg, 0
    .endr
    movq    %rsi, %rdi
    xorl    %ecx, %ecx
    cld
.Llength:
    lodsb
    testb   %al, %al
    jz      .Lcompare
    incq    %rcx
    jmp     .Llength
.Lcompare:
    movq    %rdi, %rsi
    addq    %rcx, %rdi
    shrq    $1, %rcx
    jz      .Lyes                        # No reads outside empty or single strings
.Lcompare_pair:
    decq    %rdi
    movb    (%rsi), %al
    movb    (%rdi), %ah
    cmpb    %ah, %al
    jne     .Lno
    incq    %rsi
    decq    %rcx
    jnz     .Lcompare_pair
.Lyes:
    clc
    jmp     .Lrestore
.Lno:
    stc
.Lrestore:
    .irp    reg, rsi, rdi, rcx, rax
    popq    %\reg
    .cfi_restore %\reg
    .cfi_adjust_cfa_offset -8
    .endr
    ret
    .cfi_endproc
    .size   Palindrome.check, .-Palindrome.check

    .section .note.GNU-stack,"",@progbits
