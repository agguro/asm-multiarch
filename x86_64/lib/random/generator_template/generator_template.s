# =============================================================================
# Project:      asm-linux-maintenance
# File:         generator_template.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Convert a replaceable generator hook to four scalar result types.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "../seed.inc"

    .ifndef external_hook
    .include "constant.inc"
    .endif

    .ifndef immediate
    .section .rodata
    .balign 8
one_f64:
    .double 1.0
one_f32:
    .float  1.0
    .endif

    .section .text

    .macro  sample
    subq    $8, %rsp
    call    _do_math@PLT
    addq    $8, %rsp
    .endm

# Function:     get_random_int32
# Input:        None.
# Output:       eax = high dword of the hook result.
# Clobbers:     SysV caller-saved registers and flags.
    .global get_random_int32
    .type   get_random_int32, @function
get_random_int32:
    sample
    shrq    $32, %rax
    ret
    .size   get_random_int32, .-get_random_int32

# Function:     get_random_int64
# Input:        None.
# Output:       rax = full hook result.
# Clobbers:     SysV caller-saved registers and flags.
    .global get_random_int64
    .type   get_random_int64, @function
get_random_int64:
    jmp     _do_math@PLT
    .size   get_random_int64, .-get_random_int64

# Function:     get_random_float32
# Input:        None.
# Output:       xmm0 = low 23 bits divided by 2^23 as binary32.
# Clobbers:     SysV caller-saved registers and flags.
    .global get_random_float32
    .type   get_random_float32, @function
get_random_float32:
    sample
    andl    $0x007fffff, %eax
    orl     $0x3f800000, %eax           # Exponent of 1.0 gives [1,2)
    movd    %eax, %xmm0
    .ifdef  immediate
    movl    $0x3f800000, %eax
    movd    %eax, %xmm1
    .else
    movss   one_f32(%rip), %xmm1
    .endif
    subss   %xmm1, %xmm0
    ret
    .size   get_random_float32, .-get_random_float32

# Function:     get_random_float64
# Input:        None.
# Output:       xmm0 = low 52 bits divided by 2^52 as binary64.
# Clobbers:     SysV caller-saved registers and flags.
    .global get_random_float64
    .type   get_random_float64, @function
get_random_float64:
    sample
    movabsq $0x000fffffffffffff, %rcx
    andq    %rcx, %rax
    movabsq $0x3ff0000000000000, %rcx
    orq     %rcx, %rax
    movq    %rax, %xmm0
    .ifdef  immediate
    movq    %rcx, %xmm1
    .else
    movsd   one_f64(%rip), %xmm1
    .endif
    subsd   %xmm1, %xmm0
    ret
    .size   get_random_float64, .-get_random_float64

    .section .note.GNU-stack,"",@progbits
