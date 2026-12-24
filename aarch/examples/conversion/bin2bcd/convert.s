// =============================================================================
// Project:      asm-linux-maintenance
// File:         convert.s
// Description:  Shift binary into sixteen packed digits with add-three fixes.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .rodata
    .balign 8
maximum:
    .quad   9999999999999999

    .section .text
    .p2align 2

// Bin2bcd takes an unsigned 64-bit x0. Return the lowest sixteen decimal
// digits packed in x0, silently discarding higher digits. Clobbers AAPCS64
// volatile registers and NZCV. Calls the Hacker's Delight bisection routine.
    .global Bin2bcd
    .type   Bin2bcd, %function
Bin2bcd:
    .cfi_startproc
    cmp     x0, #9
    b.ls    .Ldone
    stp     x0, x30, [sp, #-16]!
    .cfi_def_cfa_offset 16
    .cfi_offset x30, -8
    bl      nlz_bisect
    ldp     x1, x30, [sp], #16
    .cfi_restore x30
    .cfi_def_cfa_offset 0
    adr     x2, maximum
    ldr     x2, [x2]
    cmp     x1, x2
    cset    w2, hi                  // Overflow needs every correction slot
    mov     w3, #61
    sub     w3, w3, w0
    lsl     x1, x1, x0              // Align the leading one
    lsr     x0, x1, #61             // First three bits need no correction
    lsl     x1, x1, #3
    cmp     x0, #5
    b.lo    .Lshift
.Ladjust:
    // Four pending shifts multiply by sixteen. For a result fitting
    // sixteen digits, each such group guarantees one unused high digit.
    lsr     w4, w3, #2
    cmp     w2, #0
    csel    w4, w4, wzr, eq
    mov     w5, #16
    sub     w5, w5, w4
.Ldigit:
    and     w6, w0, #15
    cmp     w6, #5
    add     x7, x0, #3              // Doubling the bias bridges 10 to 16
    csel    x0, x7, x0, hs
    ror     x0, x0, #4
    subs    w5, w5, #1
    b.ne    .Ldigit
    lsl     w4, w4, #2
    ror     x0, x0, x4
.Lshift:
    adds    x1, x1, x1
    adc     x0, x0, x0              // Feed the next binary bit via carry
    subs    w3, w3, #1
    b.ne    .Ladjust
.Ldone:
    ret
    .cfi_endproc
    .size   Bin2bcd, .-Bin2bcd
    .global convert_word
    .set    convert_word, Bin2bcd

    .section .note.GNU-stack,"",%progbits
