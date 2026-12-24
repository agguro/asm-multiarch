# =============================================================================
# Project:      asm-linux-maintenance
# File:         bcd_rotate.s
# Description:  Archive binary-to-decimal rotation and carry-chain variants.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Preserve even the historical scratch registers, including caller-saved ones.
    .macro save regs:vararg
    .irp    reg, \regs
    pushq   %\reg
    .cfi_adjust_cfa_offset 8
    .cfi_rel_offset %\reg, 0
    .endr
    .endm
    .macro restore regs:vararg
    .irp    reg, \regs
    popq    %\reg
    .cfi_restore %\reg
    .cfi_adjust_cfa_offset -8
    .endr
    .endm

# Function:     nibblebin2bcd.packed
# Input:        Low four bits of dil.
# Output:       rax = two packed digits, units low.
# Clobbers:     flags only. Eight stack bytes.
    .global nibblebin2bcd.packed
    .type   nibblebin2bcd.packed, @function
nibblebin2bcd.packed:
    .cfi_startproc
.Lnibble:
    save    rdx
    movl    %edi, %eax
    andl    $15, %eax
    rorq    $1, %rax                    # Three high bits form the initial digit
    movb    %al, %dl
    addb    $3, %dl
    andb    $8, %dl
    shrb    $3, %dl
    addb    %dl, %al
    shlb    $1, %dl
    addb    %dl, %al
    rolq    $1, %rax
    restore rdx
    ret
    .cfi_endproc
    .size   nibblebin2bcd.packed, .-nibblebin2bcd.packed

# Narrow inputs leave ample room above the packed accumulator for all
# remaining source bits. Rotate each one into the adjusted low field.
    .macro rotate_small count, threes, markers
    save    rcx, rdx
    movl    $\count, %ecx
    rorq    %cl, %rax
1:
    leaq    \threes(%rax), %rdx
    andl    $\markers, %edx
    shrq    $3, %rdx
    addq    %rdx, %rax
    shlq    $1, %rdx
    addq    %rdx, %rax
    rolq    $1, %rax
    loop    1b
    restore rdx, rcx
    .endm

# Function:     bytebin2bcd.packed
# Input:        dil = unsigned byte.
# Output:       rax = three packed digits.
# Clobbers:     flags only. Sixteen stack bytes.
    .global bytebin2bcd.packed
    .type   bytebin2bcd.packed, @function
bytebin2bcd.packed:
    .cfi_startproc
.Lbyte:
    movzbl  %dil, %eax
    rotate_small 5, 0x33, 0x88
    ret
    .cfi_endproc
    .size   bytebin2bcd.packed, .-bytebin2bcd.packed

# Function:     wordbin2bcd.packed
# Input:        di = unsigned word.
# Output:       rax = five packed digits.
# Clobbers:     flags only. Sixteen stack bytes.
    .global wordbin2bcd.packed
    .type   wordbin2bcd.packed, @function
wordbin2bcd.packed:
    .cfi_startproc
.Lword:
    movzwl  %di, %eax
    rotate_small 13, 0x3333, 0x8888
    ret
    .cfi_endproc
    .size   wordbin2bcd.packed, .-wordbin2bcd.packed

# Adjust all nibbles >= 5 without data-dependent branches.
    .macro correct reg
    leaq    (\reg,%r9), %r8
    andq    %r10, %r8
    shrq    $3, %r8
    leaq    (%r8,%r8,2), %r8
    addq    %r8, \reg
    .endm

# Function:     dwordbin2bcd.packed
# Input:        edi = unsigned dword.
# Output:       rax = ten packed digits.
# Clobbers:     flags only. Forty stack bytes.
    .global dwordbin2bcd.packed
    .type   dwordbin2bcd.packed, @function
dwordbin2bcd.packed:
    .cfi_startproc
.Ldword:
    save    rcx, rdx, r8, r9, r10
    movl    %edi, %eax
    rorq    $29, %rax
    movq    %rax, %rdx                  # Separate pending bits from digit nine
    andl    $7, %eax
    movl    $29, %ecx
    movabsq $0x333333333, %r9
    movabsq $0x888888888, %r10
.Ldstep:
    correct %rax
    shlq    $1, %rdx
    rclq    $1, %rax
    loop    .Ldstep
    restore r10, r9, r8, rdx, rcx
    ret
    .cfi_endproc
    .size   dwordbin2bcd.packed, .-dwordbin2bcd.packed

# Function:     qwordbin2bcd.packed
# Input:        rdi = unsigned quadword.
# Output:       rdx:rax = twenty packed digits.
# Clobbers:     flags only. Forty stack bytes.
    .global qwordbin2bcd.packed
    .type   qwordbin2bcd.packed, @function
qwordbin2bcd.packed:
    .cfi_startproc
.Lqword:
    save    rbx, rcx, r8, r9, r10
    movq    %rdi, %rax
    shrq    $61, %rax
    xorl    %edx, %edx                  # High digits must not depend on caller
    leaq    (,%rdi,8), %rbx
    movl    $61, %ecx
    movabsq $0x3333333333333333, %r9
    movabsq $0x8888888888888888, %r10
.Lqstep:
    correct %rax
    correct %rdx
    shlq    $1, %rbx
    rclq    $1, %rax
    rclq    $1, %rdx
    loop    .Lqstep
    restore r10, r9, r8, rcx, rbx
    ret
    .cfi_endproc
    .size   qwordbin2bcd.packed, .-qwordbin2bcd.packed

# Align the stack across the local packed conversion.
    .macro pack target
    subq    $8, %rsp
    .cfi_adjust_cfa_offset 8
    call    \target
    addq    $8, %rsp
    .cfi_adjust_cfa_offset -8
    .endm

# Function:     nibblebin2bcd.unpacked
# Input:        Low four bits of dil.
# Output:       rax = two digit bytes, units in al.
# Clobbers:     flags only. Calls the local packed nibble path.
    .global nibblebin2bcd.unpacked
    .type   nibblebin2bcd.unpacked, @function
nibblebin2bcd.unpacked:
    .cfi_startproc
    pack    .Lnibble
    shlw    $4, %ax
    shrb    $4, %al
    ret
    .cfi_endproc
    .size   nibblebin2bcd.unpacked, .-nibblebin2bcd.unpacked

# Function:     bytebin2bcd.unpacked
# Input:        dil = unsigned byte.
# Output:       rax = three digit bytes, units in al.
# Clobbers:     flags only. Calls the local packed byte path.
    .global bytebin2bcd.unpacked
    .type   bytebin2bcd.unpacked, @function
bytebin2bcd.unpacked:
    .cfi_startproc
    pack    .Lbyte
    shlq    $8, %rax
    rorw    $4, %ax
    rorb    $4, %al
    ret
    .cfi_endproc
    .size   bytebin2bcd.unpacked, .-bytebin2bcd.unpacked

# Expand eight nibbles at a time; register must be zero above bit 31.
    .macro space_digits reg
    movq    \reg, %r9
    shlq    $16, %r9
    orq     %r9, \reg
    movabsq $0x0000ffff0000ffff, %rcx
    andq    %rcx, \reg
    movq    \reg, %r9
    shlq    $8, %r9
    orq     %r9, \reg
    movabsq $0x00ff00ff00ff00ff, %rcx
    andq    %rcx, \reg
    movq    \reg, %r9
    shlq    $4, %r9
    orq     %r9, \reg
    movabsq $0x0f0f0f0f0f0f0f0f, %rcx
    andq    %rcx, \reg
    .endm

# Function:     wordbin2bcd.unpacked
# Input:        di = unsigned word.
# Output:       rax = five digit bytes, units in al.
# Clobbers:     flags only. Calls the local packed word path.
    .global wordbin2bcd.unpacked
    .type   wordbin2bcd.unpacked, @function
wordbin2bcd.unpacked:
    .cfi_startproc
    pack    .Lword
    save    rcx, r9
    space_digits %rax
    restore r9, rcx
    ret
    .cfi_endproc
    .size   wordbin2bcd.unpacked, .-wordbin2bcd.unpacked

# Function:     dwordbin2bcd.unpacked
# Input:        edi = unsigned dword.
# Output:       rdx:rax = ten digit bytes, units in al.
# Clobbers:     flags only. Calls the local packed dword path.
    .global dwordbin2bcd.unpacked
    .type   dwordbin2bcd.unpacked, @function
dwordbin2bcd.unpacked:
    .cfi_startproc
    pack    .Ldword
    save    rcx, r9
    movq    %rax, %rdx
    shrq    $32, %rdx
    shll    $4, %edx
    rorb    $4, %dl                     # Separate the high pair
    movl    %eax, %eax
    space_digits %rax
    restore r9, rcx
    ret
    .cfi_endproc
    .size   dwordbin2bcd.unpacked, .-dwordbin2bcd.unpacked

# Function:     qwordbin2bcd.unpacked
# Input:        rdi = unsigned quadword.
# Output:       r8:rdx:rax = twenty digit bytes, units in al.
# Clobbers:     flags only. Calls the local packed quadword path.
    .global qwordbin2bcd.unpacked
    .type   qwordbin2bcd.unpacked, @function
qwordbin2bcd.unpacked:
    .cfi_startproc
    pack    .Lqword
    save    rcx, r9
    shll    $4, %edx
    rorw    $4, %dx
    shll    $8, %edx
    rorw    $4, %dx
    rorb    $4, %dl
    movq    %rdx, %r8                   # Preserve the four leading digits
    movq    %rax, %rdx
    shrq    $32, %rdx
    movl    %eax, %eax
    space_digits %rax
    space_digits %rdx
    restore r9, rcx
    ret
    .cfi_endproc
    .size   qwordbin2bcd.unpacked, .-qwordbin2bcd.unpacked

    .section .note.GNU-stack,"",@progbits
