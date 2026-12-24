# =============================================================================
# Project:      asm-linux-maintenance
# File:         libpyfunctions.s
# Author:       agguro
# Description:  Export a 64-bit square function for Python ctypes.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Macro:        begin_proc
# Input:        Symbol to export. The caller follows the SysV AMD64 ABI.
# Output:       Establish a frame and optionally load the GOT base into rbx.
# Clobbers:     rbp and rbx until end_proc restores them.
    .macro begin_proc name
    .global \name
    .type   \name, @function
    \name:
    pushq   %rbp
    movq    %rsp, %rbp
    pushq   %rbx
    .if WITH_GOT
    # RIP-relative addressing replaces the NASM call/pop address idiom.
    leaq    _GLOBAL_OFFSET_TABLE_(%rip), %rbx
    .endif
    .endm

# Macro:        end_proc
# Input:        Symbol opened by begin_proc and its intact frame.
# Output:       Restore saved registers and return to the caller.
# Clobbers:     None beyond the procedure body.
    .macro end_proc name
    popq    %rbx
    popq    %rbp
    ret
    .size   \name, .-\name
    .endm

# Function:     square
# Input:        rdi = 64-bit integer.
# Output:       rax = low 64 bits of the square.
# Clobbers:     rax and arithmetic flags.
    begin_proc square
    movq    %rdi, %rax
    imulq   %rdi, %rax
    end_proc square

    .section .note.GNU-stack,"",@progbits
