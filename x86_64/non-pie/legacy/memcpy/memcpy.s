# =============================================================================
# Project:      asm-linux-maintenance
# File:         memcpy.s
# Description:  Aligned SSE2 copy with alignment dispatch and bypass stores.
# Author:       Agner Fog, created 2008-07-09, last modified 2008-08-24
# Architecture: i386 | Linux cdecl | AT&T Syntax
# =============================================================================
# Copyright (c) 2008 GNU General Public License www.gnu.org/copyleft/gpl.html
# Original MASM example from www.agner.org/optimize/asmexamples.zip

    .section .data
    .balign 4
    .global _CacheBypassLimit, _NonTempMoveLimit
    .type   _CacheBypassLimit, @object
_CacheBypassLimit:
    .long   0x400000
    .size   _CacheBypassLimit, 4
    .set    _NonTempMoveLimit, _CacheBypassLimit

    .section .text
# Function:     _memcpy
# Input:        cdecl destination, source, byte count. Disjoint ranges.
# Output:       eax = original destination.
# Clobbers:     eax, ecx, edx, xmm0..xmm5, flags.
    .global _memcpy, __memcpyEntry2
    .type   _memcpy, @function
_memcpy:
    pushl   %esi
    pushl   %edi
    movl    12(%esp), %edi
    movl    16(%esp), %esi
    movl    20(%esp), %ecx
# Internal entry from _memmove with the same saved registers and arguments.
__memcpyEntry2:
    .include "blocks.inc"
    .size   _memcpy, .-_memcpy
    .section .note.GNU-stack,"",@progbits
