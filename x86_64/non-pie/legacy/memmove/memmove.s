# =============================================================================
# Project:      asm-linux-maintenance
# File:         memmove.s
# Description:  Reverse aligned SSE2 copy for overlapping destinations.
# Author:       Agner Fog, created and last modified 2008-07-09
# Architecture: i386 | Linux cdecl | AT&T Syntax
# =============================================================================
# Copyright (c) 2008 GNU General Public License www.gnu.org/copyleft/gpl.html
# Original MASM example from www.agner.org/optimize/asmexamples.zip

    .equ    backward, 1
    .section .text
# Function:     _memmove
# Input:        cdecl destination, source, byte count. Ranges may overlap.
# Output:       eax = original destination.
# Clobbers:     eax, ecx, edx, xmm0..xmm3, flags.
    .global _memmove
    .type   _memmove, @function
_memmove:
    pushl   %esi
    pushl   %edi
    movl    12(%esp), %edi
    movl    16(%esp), %esi
    movl    20(%esp), %ecx
    movl    %edi, %eax
    subl    %esi, %eax                  # A lower destination wraps to a large
    cmpl    %ecx, %eax                  # unsigned distance and can copy forward.
    jae     __memcpyEntry2
    .include "blocks.inc"
    .size   _memmove, .-_memmove
    .section .note.GNU-stack,"",@progbits
