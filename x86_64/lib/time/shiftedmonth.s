# =============================================================================
# Project:      asm-linux-maintenance
# File:         shiftedmonth.s
# Author:       Aguas Guerreiro Roberto (agguro)
# Description:  Renumber months with March as month one.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     easter_shifted_month
# Input:        rdi = month, January 1 through December 12.
# Output:       rax = March-based month in 1..12.
# Clobbers:     flags. Leaf without memory access.
    .global easter_shifted_month
    .type   easter_shifted_month, @function
easter_shifted_month:
    .cfi_startproc
    movl    %edi, %eax
    andl    $15, %eax
    subw    $3, %ax                     # January and February borrow into ah
    andw    $0xf40f, %ax
    notb    %ah                         # Wrap mask: 0x0b on borrow, else 0xff
    andb    %ah, %al
    incb    %al
    andl    $15, %eax
    ret
    .cfi_endproc
    .size   easter_shifted_month, .-easter_shifted_month

# Function:     shiftedmonth (archive alias)
# Input:        rdi = calendar month in 1..12.
# Output:       rax = March-based month.
# Clobbers:     flags. Same code as easter_shifted_month.
    .global shiftedmonth
    .type   shiftedmonth, @function
    .set    shiftedmonth, easter_shifted_month
    .size   shiftedmonth, .-easter_shifted_month

    .section .note.GNU-stack,"",@progbits
