# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Belgian Rijksregister number checksum.
# Author:       Template by agguro (2012)
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "validation/mod97.inc"
    .macro  check_number
    movq    %rax, %r12                  # Save the original for the second attempt.
    complement_check
    jnc     .Lvalid
    movq    %r12, %rax
    complement_check 2000000000
.Lvalid:
    .endm
    modulo_program "berrn", "Belgian Rijksregister number check in GNU assembly.", 11, "Belgian Rijksregister number"
