# =============================================================================
# Project:      asm-linux-maintenance
# File:         checkparity.s
# Description:  Verify low-bit byte parity and high-bit quadword parity.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# Source:       checkparitybit.asm, updated 17/04/2021, and basics/checkparity.
# =============================================================================

    .section .text

# Function:     checkparitybit / checkparity
# Input:        dil = seven data bits and parity at bit zero, esi = 0 even, 1 odd.
# Output:       eax = 1 if consistent, 0 on mismatch.
# Clobbers:     rcx, flags.
    .global checkparitybit, checkparity
    .type   checkparitybit, @function
    .type   checkparity, @function
checkparitybit:
checkparity:
    movzbl  %dil, %eax
    shrl    $1, %eax
    addl    $0, %eax                    # PF depends only on the low byte
    pushfq
    popq    %rcx
    andl    $4, %ecx
    shrl    $2, %ecx
    xorl    $1, %ecx                    # PF is set on even population
    xorl    %esi, %ecx
    shll    $1, %eax
    addl    %ecx, %eax                  # Restore data and computed parity bit
    cmpb    %dil, %al
    sete    %al
    movzbl  %al, %eax
    ret
    .size   checkparitybit, .-checkparitybit
    .size   checkparity, .-checkparity

# Function:     checkparity63
# Input:        rdi = data with parity at bit 63, esi = 0 even, 1 odd.
# Output:       eax = 1 if consistent, 0 on mismatch. edx = expected bit.
# Clobbers:     rcx, flags.
    .global checkparity63
    .type   checkparity63, @function
checkparity63:
    movl    %esi, %eax                  # AH starts at zero for either variant
    movq    %rdi, %rdx
    movl    $8, %ecx
    clc
    rclq    $1, %rdx
    adcb    $0, %ah                     # Keep received parity in AH
    clc
    rcrq    $1, %rdx                    # Replace parity by zero
.Lgroup:
    testq   %rdx, %rdx
    jp      .Leven
    xorb    $1, %al                     # Each odd byte toggles the prediction
.Leven:
    shrq    $8, %rdx
    orb     %cl, %cl
    loopnz  .Lgroup
    movzbl  %al, %edx
    cmpb    %ah, %al
    sete    %al
    movzbl  %al, %eax
    ret
    .size   checkparity63, .-checkparity63

    .section .note.GNU-stack,"",@progbits
