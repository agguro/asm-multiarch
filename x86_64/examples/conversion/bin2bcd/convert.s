# =============================================================================
# Project:      asm-linux-maintenance
# File:         convert.s
# Description:  Shift unsigned binary into packed decimal with add-three
#               corrections. Count leading zeros by the bisection method
#               described in Hacker's Delight, second edition.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     Bin2bcd
# Input:        rdi = unsigned binary quadword.
# Output:       rax = least significant sixteen packed decimal digits.
#               Higher digits are discarded without an overflow indicator.
# Clobbers:     SysV caller-saved registers and flags. No external state.
    .global Bin2bcd
    .type   Bin2bcd, @function
Bin2bcd:
    .cfi_startproc
    movq    %rdi, %rax
    cmpq    $9, %rax
    jbe     .Ldone

    pushq   %rdi                        # Preserve the input and align the call
    .cfi_adjust_cfa_offset 8
    call    nlz_bisect@PLT
    movl    %eax, %ecx                  # NLZ returns the count in rax
    popq    %rdx
    .cfi_adjust_cfa_offset -8
    movabsq $9999999999999999, %r11
    cmpq    %r11, %rdx
    seta    %r11b                       # Wider values need all correction slots
    shlq    %cl, %rdx                   # Place the leading one in bit 63
    movl    $61, %r8d                   # 64 minus the first three bits
    subl    %ecx, %r8d
    xorl    %eax, %eax
    .rept   3
    shlq    $1, %rdx
    rclq    $1, %rax
    .endr
    cmpb    $5, %al
    jb      .Lshift

.Ladjust:
    # With r bits pending, skip floor(r/4) high digits when safe. Every
    # four pending shifts multiply by 16, more than one decimal place.
    # A full-width binary input may have 20 digits, so the 16-digit bound
    # only applies when the complete value fits the result register.
    movl    %r8d, %r10d
    shrl    $2, %r10d
    testb   %r11b, %r11b
    jz      .Lbounded
    xorl    %r10d, %r10d
.Lbounded:
    movl    $16, %r9d
    subl    %r10d, %r9d
.Ldigit:
    movl    %eax, %esi
    andl    $15, %esi
    cmpl    $5, %esi
    jb      .Ladvance
    addq    $3, %rax                    # Next shift carries at ten instead of 16
.Ladvance:
    rorq    $4, %rax
    decl    %r9d
    jnz     .Ldigit
    testl   %r10d, %r10d
    jz      .Lshift
.Lrestore:
    rorq    $4, %rax
    decl    %r10d
    jnz     .Lrestore
.Lshift:
    shlq    $1, %rdx
    rclq    $1, %rax
    decl    %r8d
    jnz     .Ladjust
.Ldone:
    ret
    .cfi_endproc
    .size   Bin2bcd, .-Bin2bcd

    .section .note.GNU-stack,"",@progbits
