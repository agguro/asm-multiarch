# =============================================================================
# Project:      asm-linux-maintenance
# File:         generator_template.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Return integer and fraction views of a replaceable word hook.
# Architecture: RISC-V 64 | Linux RV64GC LP64D, FP for floating results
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
    .p2align 2
# Each getter calls the hook once without arguments. All LP64D
# volatile registers may change. Keep SP aligned even in a leaf hook.
    .macro  sample
    addi    sp, sp, -16
    sd      ra, 0(sp)
    call    _do_math
    ld      ra, 0(sp)
    addi    sp, sp, 16
    .endm
    .global get_random_int64
    .type   get_random_int64, @function
get_random_int64:
    tail    _do_math                # Return the entire word in a0
    .size   get_random_int64, .-get_random_int64

    .global get_random_int32
    .type   get_random_int32, @function
get_random_int32:
    sample
    srli    a0, a0, 32              # High dword in a0
    ret
    .size   get_random_int32, .-get_random_int32

# Put the low 23 or 52 bits under the exponent of one. Subtract
# one to return the exact binary fraction in fa0.
    .global get_random_float32
    .type   get_random_float32, @function
get_random_float32:
    sample
    slli    a0, a0, 41
    srli    a0, a0, 41
    li      t0, 0x3f800000
    or      a0, a0, t0
    fmv.w.x fa0, a0
    .ifdef  immediate
    fmv.w.x ft0, t0
    .else
    lla     t0, one_f32
    flw     ft0, 0(t0)
    .endif
    fsub.s  fa0, fa0, ft0
    ret
    .size   get_random_float32, .-get_random_float32

    .global get_random_float64
    .type   get_random_float64, @function
get_random_float64:
    sample
    slli    a0, a0, 12
    srli    a0, a0, 12
    li      t0, 0x3ff0000000000000
    or      a0, a0, t0
    fmv.d.x fa0, a0
    .ifdef  immediate
    fmv.d.x ft0, t0
    .else
    lla     t0, one_f64
    fld     ft0, 0(t0)
    .endif
    fsub.d  fa0, fa0, ft0
    ret
    .size   get_random_float64, .-get_random_float64

    .section .note.GNU-stack,"",@progbits
