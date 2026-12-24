// =============================================================================
// Project:      asm-linux-maintenance
// File:         engine.inc
// Description:  MT19937-64 scalar expansion, two twist loops and tempering.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// Source:       Takuji Nishimura and Makoto Matsumoto, C version 2004/9/29.
// =============================================================================

    .equ    offset, 156
    .equ    matrix, 0xb5026f5aa96619e9
    .equ    multiplier, 6364136223846793005

    .section .text

    .p2align 2
// Expand the unsigned seed in x0 and mark a twist due. All routines
// use private single-instance storage and volatile registers.
    .type   init_genrand64, %function
init_genrand64:
    adr     x1, state
    str     x0, [x1]
    mov     x2, #1
    ldr     x3, =multiplier
.Lfill:
    eor     x0, x0, x0, lsr #62
    madd    x0, x0, x3, x2
    str     x0, [x1, x2, lsl #3]
    add     x2, x2, #1
    cmp     x2, #state_size
    b.lo    .Lfill
    adr     x3, index
    str     x2, [x3]
    ret
    .size   init_genrand64, .-init_genrand64

// Combine 33 high bits of the current word with 31 low bits of
// the following word. The old low bit selects the matrix correction.
    .macro  twist
    ldr     x0, [x1, x2, lsl #3]
    ldr     x6, [x1, x4, lsl #3]
    bfi     x0, x6, #0, #31
    ldr     x6, [x1, x5, lsl #3]
    tbz     x0, #0, 1f
    eor     x6, x6, x3
1:
    eor     x0, x6, x0, lsr #1
    str     x0, [x1, x2, lsl #3]
    add     x2, x2, #1
    .endm
    .type   GenerateNumbers, %function
GenerateNumbers:
    adr     x1, state
    mov     x2, #0
    ldr     x3, =matrix
    .ifdef  wide
    // Subtree variant wraps both indices in a single loop.
.Lword:
    add     x4, x2, #1
    cmp     x4, #state_size
    csel    x4, x4, xzr, lo
    add     x5, x2, #offset
    subs    x6, x5, #state_size
    csel    x5, x6, x5, hs
    twist
    cmp     x2, #state_size
    b.lo    .Lword
    .else
    // Archive variant splits the loop at the wrap point. The final
    // word reads the already updated first word as its successor.
.Lforward:
    add     x4, x2, #1
    add     x5, x2, #offset
    twist
    cmp     x2, #(state_size-offset)
    b.lo    .Lforward
.Lwrapped:
    add     x4, x2, #1
    sub     x5, x2, #(state_size-offset)
    twist
    cmp     x2, #(state_size-1)
    b.lo    .Lwrapped
    mov     x4, #0
    mov     x5, #(offset-1)
    twist
    .endif
    ret
    .size   GenerateNumbers, .-GenerateNumbers

// Return a tempered quadword in x0. Index 313 requests the archive
// fallback seed, while index 312 needs only a fresh twist.
    .type   ExtractNumber, %function
    .set    genrand64_int64, ExtractNumber
ExtractNumber:
    adr     x9, index
    ldr     x2, [x9]
    cmp     x2, #state_size
    b.lo    .Lextract
    stp     x9, x30, [sp, #-16]!
    cmp     x2, #(state_size+1)
    b.ne    .Lrefresh
    mov     x0, #5489
    bl      init_genrand64
.Lrefresh:
    bl      GenerateNumbers
    ldp     x9, x30, [sp], #16
    mov     x2, #0
.Lextract:
    adr     x1, state
    ldr     x0, [x1, x2, lsl #3]
    add     x2, x2, #1
    str     x2, [x9]
    mov     x3, #0x5555555555555555
    and     x3, x3, x0, lsr #29
    eor     x0, x0, x3
    ldr     x3, =0x71d67fffeda60000
    and     x3, x3, x0, lsl #17
    eor     x0, x0, x3
    ldr     x3, =0xfff7eee000000000
    and     x3, x3, x0, lsl #37
    eor     x0, x0, x3
    eor     x0, x0, x0, lsr #43
    ret
    .size   ExtractNumber, .-ExtractNumber
