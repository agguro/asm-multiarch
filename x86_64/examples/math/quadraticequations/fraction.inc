# =============================================================================
# Project:      asm-linux-maintenance
# File:         fraction.inc
# Description:  Fraction objects with relative method offsets and binary GCD.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    numerator, 0
    .equ    denominator, 8
    .equ    sign, 16
    .equ    load_method, 20
    .equ    simplify_method, 24
    .equ    write_method, 28
    .equ    stride, 32

    .section .data
    .balign 8
coefficients:
    .rept   3
    .quad   0, 0
    .long   1
    .long   fraction_load-.
    .long   fraction_simplify-.
    .long   fraction_write-.
    .endr

    .section .text

    .macro  invoke method
    leaq    \method(%rsi), %r11
    movslq  (%r11), %r10
    addq    %r10, %r11
    call    *%r11
    .endm

# Function:     fraction_load
# Input:        rsi = object, rax / rdx = signed ratio.
# Output:       Store magnitudes and separate sign. Reject zero denominator.
# Clobbers:     rax, rcx, rdx, flags.
    .type   fraction_load, @function
fraction_load:
    movl    $1, %ecx
    testq   %rax, %rax
    jns     .Lden
    negq    %rax                        # Unsigned 2^63 is valid here
    negl    %ecx
.Lden:
    testq   %rdx, %rdx
    jz      .Lbad
    jns     .Lsave
    negq    %rdx
    negl    %ecx
.Lsave:
    movq    %rax, numerator(%rsi)
    movq    %rdx, denominator(%rsi)
    movl    %ecx, sign(%rsi)
    ret
    .size   fraction_load, .-fraction_load

# Function:     fraction_simplify
# Input:        rsi = loaded fraction.
# Output:       Reduce both magnitudes by Stein's binary GCD.
# Clobbers:     rax, rcx, rdx, r8, r9, flags.
    .type   fraction_simplify, @function
fraction_simplify:
    movq    numerator(%rsi), %r8
    movq    denominator(%rsi), %r9
    testq   %r8, %r8
    jnz     .Lcommon
    movq    $1, denominator(%rsi)
    ret
.Lcommon:
    xorl    %ecx, %ecx
.Lboth:
    movq    %r8, %rax
    orq     %r9, %rax
    testb   $1, %al
    jnz     .Lodd_u
    shrq    $1, %r8
    shrq    $1, %r9
    incl    %ecx
    jmp     .Lboth
.Lodd_u:
    testb   $1, %r8b
    jnz     .Lodd_v
    shrq    $1, %r8
    jmp     .Lodd_u
.Lodd_v:
    testb   $1, %r9b
    jnz     .Lorder
    shrq    $1, %r9
    jmp     .Lodd_v
.Lorder:
    cmpq    %r9, %r8
    jbe     .Lsubtract
    xorq    %r8, %r9
    xorq    %r9, %r8
    xorq    %r8, %r9
.Lsubtract:
    subq    %r8, %r9
    jne     .Lodd_v
    shlq    %cl, %r8                    # Restore common powers of two
    .irp    slot, numerator, denominator
    movq    \slot(%rsi), %rax
    xorl    %edx, %edx
    divq    %r8
    movq    %rax, \slot(%rsi)
    .endr
    ret
    .size   fraction_simplify, .-fraction_simplify

# Function:     decimal
# Input:        rax = unsigned integer, rdi = space for 20 digits.
# Output:       Advance rdi past decimal digits, including one for zero.
# Clobbers:     rax, rcx, rdx, r8, flags.
    .type   decimal, @function
decimal:
    movq    %rsp, %r8
    movl    $10, %ecx
.Ldivide:
    xorl    %edx, %edx
    divq    %rcx
    addb    $'0', %dl
    decq    %r8
    movb    %dl, (%r8)                  # At most 20 bytes in leaf red zone
    testq   %rax, %rax
    jnz     .Ldivide
.Lcopy:
    movb    (%r8), %al
    stosb
    incq    %r8
    cmpq    %rsp, %r8
    jb      .Lcopy
    ret
    .size   decimal, .-decimal

# Function:     fraction_write
# Input:        rsi = fraction, rdi = cursor, ebx = degree (0..2) or
#               -1 for standalone n/d, -2 for standalone +n/d.
# Output:       Append a signed term and advance rdi. Allow 45 bytes.
# Clobbers:     rax, rcx, rdx, r8, flags.
    .type   fraction_write, @function
fraction_write:
    subq    $8, %rsp
    cmpq    $0, numerator(%rsi)
    jne     .Lsign
    testl   %ebx, %ebx
    jns     .Lfinish
.Lsign:
    movb    $'-', %al
    cmpl    $0, sign(%rsi)
    jl      .Lemit
    cmpl    $2, %ebx
    je      .Lnum
    cmpl    $-1, %ebx
    je      .Lnum
    movb    $'+', %al
.Lemit:
    stosb
.Lnum:
    movq    numerator(%rsi), %rax
    cmpq    $1, %rax
    jne     .Lshow
    testl   %ebx, %ebx
    jg      .Lvariable
.Lshow:
    call    decimal
    testl   %ebx, %ebx
    jle     .Lslash
.Lvariable:
    movb    $'x', %al
    stosb
    cmpl    $2, %ebx
    jne     .Lslash
    movw    $0xb2c2, %ax                # UTF-8 superscript two
    stosw
.Lslash:
    movq    denominator(%rsi), %rax
    testl   %ebx, %ebx
    js      .Lshow_den
    cmpq    $1, %rax
    je      .Lfinish
.Lshow_den:
    movb    $'/', (%rdi)
    incq    %rdi
    call    decimal
.Lfinish:
    addq    $8, %rsp
    ret
    .size   fraction_write, .-fraction_write
