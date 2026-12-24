// =============================================================================
// Project:      asm-linux-maintenance
// File:         generator_template.s
// Author:       Roberto Aguas Guerreiro [agguro]
// Description:  Return integer and fraction views of a replaceable word hook.
// Architecture: AArch64 | Armv8-A Linux AAPCS64, FP for floating results
// =============================================================================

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
    .p2align 2
// Each getter calls the hook once without arguments. All AAPCS64
// volatile registers may change. Keep SP aligned even in a leaf hook.
    .macro  sample
    str     x30, [sp, #-16]!
    bl      _do_math
    ldr     x30, [sp], #16
    .endm
    .global get_random_int64
    .type   get_random_int64, %function
get_random_int64:
    b       _do_math                // Return the entire word in x0
    .size   get_random_int64, .-get_random_int64

    .global get_random_int32
    .type   get_random_int32, %function
get_random_int32:
    sample
    lsr     x0, x0, #32             // High dword in w0
    ret
    .size   get_random_int32, .-get_random_int32

// Put the low 23 or 52 bits under the exponent of one. Subtract
// one to return the exact binary fraction in s0 or d0.
    .global get_random_float32
    .type   get_random_float32, %function
get_random_float32:
    sample
    and     w0, w0, #0x007fffff
    orr     w0, w0, #0x3f800000
    fmov    s0, w0
    .ifdef  immediate
    fmov    s1, #1.0
    .else
    ldr     s1, one_f32
    .endif
    fsub    s0, s0, s1
    ret
    .size   get_random_float32, .-get_random_float32

    .global get_random_float64
    .type   get_random_float64, %function
get_random_float64:
    sample
    and     x0, x0, #0x000fffffffffffff
    orr     x0, x0, #0x3ff0000000000000
    fmov    d0, x0
    .ifdef  immediate
    fmov    d1, #1.0
    .else
    ldr     d1, one_f64
    .endif
    fsub    d0, d0, d1
    ret
    .size   get_random_float64, .-get_random_float64

    .section .note.GNU-stack,"",%progbits
