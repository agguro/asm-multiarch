# =============================================================================
# Project:      asm-linux-maintenance
# File:         bcd_reverse.s
# Description:  Decode valid packed decimal using reverse double dabble.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     nibblebcd2bin
# Input:        dil = one valid digit in its low nibble.
# Output:       rax = digit in 0..9.
# Clobbers:     flags only. Leaf without memory access.
    .global nibblebcd2bin
    .type   nibblebcd2bin, @function
nibblebcd2bin:
    .cfi_startproc
    movl    %edi, %eax
    andl    $15, %eax                   # Single decimal digits already are binary
    ret
    .cfi_endproc
    .size   nibblebcd2bin, .-nibblebcd2bin

# Function:     nibblebcd2bin_adjust
# Input:        dil = one already shifted nibble (0..12).
# Output:       rax = nibble minus three if at least five, else unchanged.
# Clobbers:     flags only. The original demonstration, not a digit decoder.
    .global nibblebcd2bin_adjust
    .type   nibblebcd2bin_adjust, @function
nibblebcd2bin_adjust:
    .cfi_startproc
    movl    %edi, %eax
    andl    $15, %eax
    movb    %al, %ah
    addb    $3, %ah                     # No carry out for a shifted digit <= 12
    andb    $8, %ah
    shrb    $2, %ah
    subb    %ah, %al
    shrb    $1, %ah
    subb    %ah, %al
    xorb    %ah, %ah
    ret
    .cfi_endproc
    .size   nibblebcd2bin_adjust, .-nibblebcd2bin_adjust

# Function:     bytebcd2bin
# Input:        dil = two packed digits.
# Output:       rax = 0..99.
# Clobbers:     flags only. Uses eight stack bytes to preserve rcx.
    .global bytebcd2bin
    .type   bytebcd2bin, @function
bytebcd2bin:
    .cfi_startproc
    pushq   %rcx
    .cfi_adjust_cfa_offset 8
    .cfi_offset %rcx, -16
    movzbl  %dil, %eax
    rorl    $1, %eax                    # Park extracted bits at the high end
    movl    $4, %ecx
.Lbyte:
    movb    %al, %ah
    addb    $0x33, %ah
    andb    $0x88, %ah
    shrb    $2, %ah
    subb    %ah, %al
    shrb    $1, %ah
    subb    %ah, %al
    xorb    %ah, %ah
    rorl    $1, %eax
    loop    .Lbyte
    roll    $5, %eax
    popq    %rcx
    .cfi_restore %rcx
    .cfi_adjust_cfa_offset -8
    ret
    .cfi_endproc
    .size   bytebcd2bin, .-bytebcd2bin

# Function:     wordbcd2bin
# Input:        di = four packed digits.
# Output:       rax = 0..9999.
# Clobbers:     flags only. Uses sixteen stack bytes for scratch preservation.
    .global wordbcd2bin
    .type   wordbcd2bin, @function
wordbcd2bin:
    .cfi_startproc
    pushq   %rcx
    .cfi_adjust_cfa_offset 8
    .cfi_offset %rcx, -16
    pushq   %rdx
    .cfi_adjust_cfa_offset 8
    .cfi_offset %rdx, -24
    movzwl  %di, %eax
    rorl    $1, %eax
    movl    $10, %ecx
.Lword:
    # Each shifted nibble >= 5 needs two subtracted, then one more.
    movw    %ax, %dx
    addw    $0x3333, %dx
    andw    $0x8888, %dx
    shrw    $2, %dx
    subw    %dx, %ax
    shrw    $1, %dx
    subw    %dx, %ax
    rorl    $1, %eax
    loop    .Lword
    roll    $11, %eax
    popq    %rdx
    .cfi_restore %rdx
    .cfi_adjust_cfa_offset -8
    popq    %rcx
    .cfi_restore %rcx
    .cfi_adjust_cfa_offset -8
    ret
    .cfi_endproc
    .size   wordbcd2bin, .-wordbcd2bin

# Function:     dwordbcd2bin
# Input:        edi = eight packed digits.
# Output:       rax = 0..99999999.
# Clobbers:     flags only. Uses 32 stack bytes for scratch preservation.
    .global dwordbcd2bin
    .type   dwordbcd2bin, @function
dwordbcd2bin:
    .cfi_startproc
    .irp    reg, rcx, rdx, r9, r10
    pushq   %\reg
    .cfi_adjust_cfa_offset 8
    .cfi_rel_offset %\reg, 0
    .endr
    movabsq $0x3333333300000000, %r9
    movabsq $0x8888888800000000, %r10
    movl    %edi, %eax
    shlq    $31, %rax                   # Upper dword holds the first shifted BCD
    movl    $24, %ecx
.Ldword:
    leaq    (%rax,%r9), %rdx            # Mask excludes already extracted bits
    andq    %r10, %rdx
    shrq    $2, %rdx
    subq    %rdx, %rax
    shrq    $1, %rdx
    subq    %rdx, %rax
    shrq    $1, %rax
    loop    .Ldword
    shrq    $7, %rax
    .irp    reg, r10, r9, rdx, rcx
    popq    %\reg
    .cfi_restore %\reg
    .cfi_adjust_cfa_offset -8
    .endr
    ret
    .cfi_endproc
    .size   dwordbcd2bin, .-dwordbcd2bin

# Function:     qwordbcd2bin
# Input:        rdi = sixteen packed digits.
# Output:       rax = 0..9999999999999999.
# Clobbers:     flags only. Uses 40 stack bytes for scratch preservation.
    .global qwordbcd2bin
    .type   qwordbcd2bin, @function
qwordbcd2bin:
    .cfi_startproc
    .irp    reg, rdx, rcx, r8, r9, r10
    pushq   %\reg
    .cfi_adjust_cfa_offset 8
    .cfi_rel_offset %\reg, 0
    .endr
    movq    %rdi, %rax
    xorl    %r8d, %r8d
    movl    $51, %ecx
    movabsq $0x3333333333333333, %r9
    movabsq $0x8888888888888888, %r10
.Lqword:
    shrq    $1, %rax                    # Never rotate an incoming flag into BCD
    rcrq    $1, %r8
    leaq    (%rax,%r9), %rdx
    andq    %r10, %rdx
    shrq    $2, %rdx
    subq    %rdx, %rax
    shrq    $1, %rdx
    subq    %rdx, %rax
    loop    .Lqword
    # The final three bits require no more decimal corrections.
    shrdq   $3, %rax, %r8
    movq    %r8, %rax
    shrq    $10, %rax                   # Sixteen digits fit in 54 bits
    .irp    reg, r10, r9, r8, rcx, rdx
    popq    %\reg
    .cfi_restore %\reg
    .cfi_adjust_cfa_offset -8
    .endr
    ret
    .cfi_endproc
    .size   qwordbcd2bin, .-qwordbcd2bin

    .section .note.GNU-stack,"",@progbits
