# =============================================================================
# Project:      asm-linux-maintenance
# File:         hex.inc
# Description:  Show the low byte of EBX as two uppercase hexadecimal digits.
# Author:       Karsten Scheibler, 2004-AUG-09
# Architecture: i386 | Linux private register convention | AT&T Syntax
# =============================================================================

    .section .data
printer:
    .long   write_hex
line:
    .ascii  "ebx: "
digits:
    .ascii  "00h\n"
    .equ    line_len, .-line

    .section .text
# Function:     write_hex
# Input:        bl = byte.
# Output:       Print the register line on stdout.
# Clobbers:     eax, ebx, ecx, edx and flags.
    .type   write_hex, @function
write_hex:
    movb    %bl, %bh
    shrb    $4, %bl
    andb    $15, %bh
    addb    $48, %bl
    cmpb    $58, %bl
    jb      .Llow
    addb    $7, %bl
.Llow:
    addb    $48, %bh
    cmpb    $58, %bh
    jb      .Lprint
    addb    $7, %bh
.Lprint:
    movw    %bx, digits
    write   line, line_len
    ret
    .size   write_hex, .-write_hex
