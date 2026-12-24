// =============================================================================
// Project:      asm-linux-maintenance
// File:         ascii_case.inc
// Description:  In-place ASCII case bodies selected by FILTER and WIDTH.
//               Preserve x0. Legacy uses two cursors, scalar uses comparison
//               masks and NEON processes aligned groups of 16, 32 or 64 bytes.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .equ    UPPER, 1
    .equ    LOWER, 2
    .equ    TOGGLE, 3
    .equ    CASE_BIT, 32
    .if     FILTER == UPPER
    .equ    FIRST, 'a'
    .else
    .equ    FIRST, 'A'
    .endif

    .ifdef  LEGACY
    // Save temporary registers and walk distinct load and store cursors.
    stp     x1, x2, [sp, #-32]!
    str     x3, [sp, #16]
    mov     x1, x0
    mov     x2, x0
.Lscan:
    ldrb    w3, [x1], #1
    cbz     w3, .Lrestore
    .if     FILTER != UPPER
    cmp     w3, #'A'
    b.lo    .Lcopy
    cmp     w3, #'Z'
    b.ls    .Lchange
    .endif
    .if     FILTER != LOWER
    cmp     w3, #'a'
    b.lo    .Lcopy
    cmp     w3, #'z'
    b.hi    .Lcopy
    .else
    b       .Lcopy
    .endif
.Lchange:
    eor     w3, w3, #CASE_BIT
.Lcopy:
    strb    w3, [x2], #1
    b       .Lscan
.Lrestore:
    ldr     x3, [sp, #16]
    ldp     x1, x2, [sp], #32
    ret
    .else

    mov     x1, x0
    .if     WIDTH == 1
.Lscalar:
    ldrb    w2, [x1]
    cbz     w2, .Ldone
    sub     w3, w2, #FIRST
    cmp     w3, #25
    .ifdef  BRANCH
    b.ls    .Lflip
    sub     w3, w2, #'a'
    cmp     w3, #25
    b.hi    .Ladvance
.Lflip:
    eor     w2, w2, #CASE_BIT
    strb    w2, [x1]
.Ladvance:
    add     x1, x1, #1
    .else
    cset    w3, ls
    .if     FILTER == TOGGLE
    sub     w4, w2, #'a'
    cmp     w4, #25
    cset    w4, ls
    orr     w3, w3, w4
    .endif
    eor     w2, w2, w3, lsl #5      // Boolean becomes the ASCII case bit
    strb    w2, [x1], #1
    .endif
    b       .Lscalar
    .else

    // Inspect every lane before writing any part of the block. The
    // unsigned minimum is zero exactly when a terminator is present.
    .macro  inspect_block reg, offset
    ldr     q\reg, [x1, #\offset]
    uminv   b4, v\reg\().16b
    umov    w2, v4.b[0]
    cbz     w2, .Lbyte
    .endm
    .macro  transform_block reg, offset
    .if     FILTER == TOGGLE
    bic     v4.16b, v\reg\().16b, v7.16b
    sub     v4.16b, v4.16b, v5.16b
    .else
    sub     v4.16b, v\reg\().16b, v5.16b
    .endif
    cmhs    v4.16b, v6.16b, v4.16b
    and     v4.16b, v4.16b, v7.16b
    eor     v\reg\().16b, v\reg\().16b, v4.16b
    str     q\reg, [x1, #\offset]
    .endm

    movi    v5.16b, #FIRST
    movi    v6.16b, #25
    movi    v7.16b, #CASE_BIT
    b       .Lalign
.Lbyte:
    ldrb    w2, [x1]
    cbz     w2, .Ldone
    .if     FILTER == TOGGLE
    bic     w3, w2, #CASE_BIT
    sub     w3, w3, #FIRST
    .else
    sub     w3, w2, #FIRST
    .endif
    cmp     w3, #25
    b.hi    .Lskip
    eor     w2, w2, #CASE_BIT
    strb    w2, [x1]
.Lskip:
    add     x1, x1, #1
.Lalign:
    tst     x1, #(WIDTH-1)
    b.ne    .Lbyte
.Lblock:
    inspect_block 0, 0
    .if     WIDTH >= 32
    inspect_block 1, 16
    .endif
    .if     WIDTH == 64
    inspect_block 2, 32
    inspect_block 3, 48
    .endif
    transform_block 0, 0
    .if     WIDTH >= 32
    transform_block 1, 16
    .endif
    .if     WIDTH == 64
    transform_block 2, 32
    transform_block 3, 48
    .endif
    add     x1, x1, #WIDTH
    b       .Lblock
    .endif
.Ldone:
    ret
    .endif
