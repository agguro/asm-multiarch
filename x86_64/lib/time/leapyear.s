# =============================================================================
# Project:      asm-linux-maintenance
# File:         leapyear.s
# Description:  Gregorian leap-year rules for binary and packed decimal years.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     leapyear
# Input:        rdi = unsigned binary year.
# Output:       rax = one if leap, zero otherwise.
# Clobbers:     flags only. Preserve the archive's extra register guarantees.
    .global leapyear
    .type   leapyear, @function
leapyear:
    .cfi_startproc
    pushq   %rbx
    .cfi_adjust_cfa_offset 8
    .cfi_offset %rbx, -16
    pushq   %rcx
    .cfi_adjust_cfa_offset 8
    .cfi_offset %rcx, -24
    pushq   %rdx
    .cfi_adjust_cfa_offset 8
    .cfi_offset %rdx, -32
    xorl    %ecx, %ecx
    testb   $3, %dil
    jnz     .Lrestore
    incl    %ecx
    movq    %rdi, %rax
    xorl    %edx, %edx
    movl    $100, %ebx
    divq    %rbx
    testq   %rdx, %rdx
    jnz     .Lrestore
    testb   $3, %al                     # Century must itself divide by four
    jz      .Lrestore
    decl    %ecx
.Lrestore:
    movl    %ecx, %eax
    popq    %rdx
    .cfi_restore %rdx
    .cfi_adjust_cfa_offset -8
    popq    %rcx
    .cfi_restore %rcx
    .cfi_adjust_cfa_offset -8
    popq    %rbx
    .cfi_restore %rbx
    .cfi_adjust_cfa_offset -8
    ret
    .cfi_endproc
    .size   leapyear, .-leapyear

# Function:     is_leapyear (also is_leapyear_bin)
# Input:        rdi = unsigned binary year.
# Output:       rax = one if divisible by four except non-400 centuries.
# Clobbers:     rdx, r8, flags. Leaf, no stack access.
    .global is_leapyear
    .global is_leapyear_bin
    .type   is_leapyear, @function
    .type   is_leapyear_bin, @function
is_leapyear:
is_leapyear_bin:
    .cfi_startproc
.Lbinary:
    xorl    %eax, %eax
    testb   $3, %dil
    jnz     .Ldone
    movq    %rdi, %rax
    xorl    %edx, %edx
    movl    $100, %r8d
    divq    %r8
    testq   %rdx, %rdx
    jz      .Lcentury
    movl    $1, %eax
    ret
.Lcentury:
    testb   $3, %al
    setz    %al
    movzbl  %al, %eax
.Ldone:
    ret
    .cfi_endproc
    .size   is_leapyear, .-is_leapyear
    .size   is_leapyear_bin, .-is_leapyear_bin

# Function:     is_leapyear_packedbcd
# Input:        di = four valid packed decimal digits, 0000..9999.
# Output:       rax = one for a leap year, zero otherwise.
# Clobbers:     rcx, flags. Branchless leaf; no stack or memory access.
    .global is_leapyear_packedbcd
    .type   is_leapyear_packedbcd, @function
is_leapyear_packedbcd:
    .cfi_startproc
    movzwl  %di, %eax
    movl    %eax, %ecx
    shrl    $8, %ecx
    testb   %al, %al
    cmovzl  %ecx, %eax                 # Test century digits for years xx00
    movl    %eax, %ecx
    shrl    $4, %ecx
    leal    (%rax,%rcx,2), %eax         # 10*tens + units mod 4 = 2*tens + units
    testb   $3, %al
    setz    %al
    movzbl  %al, %eax
    ret
    .cfi_endproc
    .size   is_leapyear_packedbcd, .-is_leapyear_packedbcd

# Function:     is_leapyear_packedbcd_horner
# Input:        di = four valid packed decimal digits.
# Output:       rax = Gregorian leap predicate, as in the staging alternative.
# Clobbers:     rdi, rcx, rdx, r8, flags. Tail transfers to the binary path.
    .global is_leapyear_packedbcd_horner
    .type   is_leapyear_packedbcd_horner, @function
is_leapyear_packedbcd_horner:
    .cfi_startproc
    movzwl  %di, %edx
    xorl    %edi, %edi
    movl    $4, %ecx
.Ldigit:
    rolw    $4, %dx
    movl    %edx, %eax
    andl    $15, %eax
    imull   $10, %edi, %edi
    addl    %eax, %edi
    loop    .Ldigit
    jmp     .Lbinary
    .cfi_endproc
    .size   is_leapyear_packedbcd_horner, .-is_leapyear_packedbcd_horner

    .section .note.GNU-stack,"",@progbits
