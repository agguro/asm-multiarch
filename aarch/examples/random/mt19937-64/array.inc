// =============================================================================
// Project:      asm-linux-maintenance
// File:         array.inc
// Description:  Array initialization and 1000 outputs in five-column rows.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// Source:       Takuji Nishimura and Makoto Matsumoto, C version 2004/9/29.
// =============================================================================

    .include "linux.inc"

    .section .bss
    .balign 8
state:
    .skip   8*state_size
output:
    .skip   106*200+1

    .section .data
    .balign 8
index:
    .quad   state_size+1

    .section .rodata
    .balign 8
keys:
    .quad   0x12345, 0x23456, 0x34567, 0x45678
title:
    .ascii  "1000 outputs of genrand64_int64()\n"
    .equ    title_len, .-title

    .section .text
    .p2align 2
// Print 200 five-field rows and a final blank line. The fallback
// variant leaves the index sentinel intact for the first extraction.
    .global _start
    .type   _start, %function
_start:
    .ifndef fallback
    adr     x0, keys
    mov     x1, #4
    bl      init_by_array64
    .endif
    mov     w0, #STDOUT
    adr     x1, title
    mov     x2, #title_len
    bl      write_span
    tbnz    x0, #63, .Lerror
    adr     x19, output
    mov     w20, #200
.Lrow:
    mov     w21, #5
.Lfield:
    bl      genrand64_int64
    mov     x1, x19
    bl      print_uint64
    mov     w0, #32
    strb    w0, [x19, #20]
    add     x19, x19, #21
    subs    w21, w21, #1
    b.ne    .Lfield
    mov     w0, #10
    strb    w0, [x19], #1
    subs    w20, w20, #1
    b.ne    .Lrow
    strb    w0, [x19]
    mov     w0, #STDOUT
    adr     x1, output
    mov     x2, #(106*200+1)
    bl      write_span
    tbnz    x0, #63, .Lerror
    mov     w0, #0
    b       .Lexit
.Lerror:
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

// Input x0 key array and x1 positive quadword count. The first
// pass adds key and key index. The second subtracts the state index.
// Slot zero mirrors the last word when traversal returns to slot one.
    .macro  pass factor, keyed
    ldr     x7, =\factor
1:
    sub     x8, x2, #1
    ldr     x0, [x1, x8, lsl #3]
    eor     x0, x0, x0, lsr #62
    mul     x0, x0, x7
    ldr     x8, [x1, x2, lsl #3]
    eor     x0, x0, x8
    .if     \keyed
    ldr     x8, [x4, x6, lsl #3]
    add     x0, x0, x8
    add     x0, x0, x6
    add     x6, x6, #1
    cmp     x6, x5
    csel    x6, x6, xzr, lo
    .else
    sub     x0, x0, x2
    .endif
    str     x0, [x1, x2, lsl #3]
    add     x2, x2, #1
    cmp     x2, #state_size
    b.lo    2f
    str     x0, [x1]
    mov     x2, #1
2:
    subs    x3, x3, #1
    b.ne    1b
    .endm
    .type   init_by_array64, %function
init_by_array64:
    stp     x0, x1, [sp, #-32]!
    str     x30, [sp, #16]
    ldr     x0, =19650218
    bl      init_genrand64
    ldr     x30, [sp, #16]
    ldp     x4, x5, [sp], #32
    adr     x1, state
    mov     x2, #1
    mov     x3, #state_size
    cmp     x3, x5
    csel    x3, x5, x3, lo
    mov     x6, #0
    pass    3935559000370003845, 1
    mov     x3, #(state_size-1)
    pass    2862933555777941757, 0
    mov     x0, #0x8000000000000000
    str     x0, [x1]
    ret
    .size   init_by_array64, .-init_by_array64

// Right-align x0 in twenty bytes at x1. Clobbers x0–x5 and NZCV.
    .type   print_uint64, %function
print_uint64:
    mov     x2, #20
    mov     x3, #10
.Ldigit:
    udiv    x4, x0, x3
    msub    x5, x4, x3, x0
    add     w5, w5, #'0'
    sub     x2, x2, #1
    strb    w5, [x1, x2]
    mov     x0, x4
    cbnz    x0, .Ldigit
    cbz     x2, .Ldone
    mov     w5, #32
.Lpad:
    subs    x2, x2, #1
    strb    w5, [x1, x2]
    b.ne    .Lpad
.Ldone:
    ret
    .size   print_uint64, .-print_uint64

    .section .note.GNU-stack,"",%progbits
