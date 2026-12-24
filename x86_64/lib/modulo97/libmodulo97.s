# =============================================================================
# Project:      asm-linux-maintenance
# File:         libmodulo97.s
# Description:  Decimal input and raw modulo 97 with carry-flag results.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     modulo97.checkLength
# Input:        rdi = expected length, rsi = NUL-terminated string.
# Output:       rax = actual length, CF set on mismatch.
# Clobbers:     rax, rcx, flags. Both inputs preserved.
    .global modulo97.checkLength
    .type   modulo97.checkLength, @function
modulo97.checkLength:
    pushq   %rdi
    movq    %rsi, %rdi
    movq    $-1, %rcx
    xorl    %eax, %eax
    cld
    repne   scasb
    notq    %rcx                        # Bytes scanned including the NUL
    leaq    -1(%rcx), %rax
    popq    %rdi
    cmpq    %rdi, %rax
    je      .Llength_ok
    stc
.Llength_ok:
    ret
    .size   modulo97.checkLength, .-modulo97.checkLength

# Function:     modulo97.parseNumber
# Input:        rdi = byte count, rsi = span of 1..19 ASCII digits.
# Output:       CF clear and rax = unsigned value, or CF set and rax = first
#               bad position (one-based). Invalid length returns position 1.
# Clobbers:     rax, rcx, rdx, flags. Both inputs preserved.
    .global modulo97.parseNumber
    .type   modulo97.parseNumber, @function
modulo97.parseNumber:
    pushq   %rsi
    movq    %rdi, %rcx
    testq   %rcx, %rcx
    jz      .Linvalid
    cmpq    $19, %rcx
    ja      .Linvalid
    xorl    %edx, %edx
    cld
.Ldigit:
    xorl    %eax, %eax
    lodsb
    subb    $48, %al
    cmpb    $9, %al
    ja      .Linvalid
    addq    %rax, %rdx
    movq    %rdx, %rax
    cmpq    $1, %rcx
    je      .Lparsed
    shlq    $1, %rax                    # Ten times the prefix is 2x + 8x.
    shlq    $3, %rdx
    addq    %rax, %rdx
    loop    .Ldigit
.Lparsed:
    clc
    popq    %rsi
    ret
.Linvalid:
    leaq    1(%rdi), %rax
    subq    %rcx, %rax
    stc
    popq    %rsi
    ret
    .size   modulo97.parseNumber, .-modulo97.parseNumber

# Function:     modulo97.check
# Input:        rdi = unsigned payload * 100 + two check digits.
# Output:       CF clear if the suffix equals payload modulo 97.
# Clobbers:     rax, rcx, rdx, rdi, r8, flags.
    .global modulo97.check
    .type   modulo97.check, @function
modulo97.check:
    movq    %rdi, %rax
    movl    $100, %ecx
    xorl    %edx, %edx
    divq    %rcx
    pushq   %rdx                        # Save suffix and align the call.
    movq    %rax, %rdi
    call    .Lcalculate
    popq    %rcx
    xorq    %rax, %rcx
    jz      .Lmatch
    stc
.Lmatch:
    ret
    .size   modulo97.check, .-modulo97.check

# Function:     modulo97.calculate
# Input:        rdi = unsigned 64-bit value.
# Output:       rax = raw remainder in 0..96.
# Clobbers:     rax, rdx, r8, flags.
    .global modulo97.calculate
    .type   modulo97.calculate, @function
modulo97.calculate:
.Lcalculate:
    movq    %rdi, %rax
    movl    $97, %r8d
    xorl    %edx, %edx
    divq    %r8
    movq    %rdx, %rax
    ret
    .size   modulo97.calculate, .-modulo97.calculate

# The basics subtree exports a different case-sensitive spelling.
    .global Modulo97.CheckLength, Modulo97.ParseNumber
    .global Modulo97.Check, Modulo97.Calculate
    .set    Modulo97.CheckLength, modulo97.checkLength
    .set    Modulo97.ParseNumber, modulo97.parseNumber
    .set    Modulo97.Check, modulo97.check
    .set    Modulo97.Calculate, modulo97.calculate

    .section .note.GNU-stack,"",@progbits
