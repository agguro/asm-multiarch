# =============================================================================
# Project:      asm-linux-maintenance
# File:         daysinmonth.s
# Author:       Aguas Guerreiro Roberto (agguro)
# Description:  Return the common-year length of a month.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     daysinmonth
# Input:        rdi = month, January 1 through December 12.
# Output:       rax = 28, 30 or 31, excluding leap days.
# Clobbers:     rcx, flags. Leaf without memory access.
    .global daysinmonth
    .type   daysinmonth, @function
daysinmonth:
    .cfi_startproc
    movl    %edi, %eax
    shrl    $3, %eax                    # August reverses odd/even long months
    xorl    %edi, %eax
    andl    $1, %eax
    orl     $30, %eax
    xorl    %ecx, %ecx
    cmpl    $2, %edi
    sete    %cl
    addl    %ecx, %ecx                  # February toggles bit 1: 30 becomes 28
    xorl    %ecx, %eax
    ret
    .cfi_endproc
    .size   daysinmonth, .-daysinmonth

# Function:     daysinmonth_legacy
# Input:        rdi = calendar month in 1..12.
# Output:       rax = common-year length, using the archived byte-mask method.
# Clobbers:     flags. Leaf without memory access.
    .global daysinmonth_legacy
    .type   daysinmonth_legacy, @function
daysinmonth_legacy:
    .cfi_startproc
    movzbl  %dil, %eax
    movb    %al, %ah
    shrb    $3, %ah
    xorb    %al, %ah
    andb    $1, %ah
    orb     $28, %ah                    # Start with 28 or 29
    subb    $2, %al
    orb     $0xf0, %al
    decb    %al                         # Only February borrows from bit 4
    shrb    $3, %al
    andb    $2, %al
    orb     %al, %ah
    shrw    $8, %ax
    ret
    .cfi_endproc
    .size   daysinmonth_legacy, .-daysinmonth_legacy

    .section .note.GNU-stack,"",@progbits
