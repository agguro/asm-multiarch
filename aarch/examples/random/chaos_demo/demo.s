// =============================================================================
// Project:      asm-linux-maintenance
// File:         demo.s
// Author:       Roberto Aguas Guerreiro [agguro]
// Description:  Show one automatic seed sample and one fixed seed sample.
// Architecture: AArch64 | Armv8-A Linux AAPCS64 with ASIMD
// =============================================================================

    .include "linux.inc"
    .section .text
    .p2align 2
// No arguments. Caller checks HWCAP_ASIMD. Return zero or one in w0
// for success or failed output. Clobbers AAPCS64 volatile state.
    .global chaos_run
    .type   chaos_run, %function
chaos_run:
    stp     x19, x30, [sp, #-48]!
    mov     w19, #2
    mov     x0, #0
.Lsample:
    bl      init_entropy
    bl      get_random_number
    bl      qwordbin2hexascii
    stp     x0, x1, [sp, #16]        // Display-order build, high digits first
    mov     w9, #10
    strb    w9, [sp, #32]
    mov     w0, #STDOUT
    add     x1, sp, #16
    mov     x2, #17
    bl      write_span
    tbnz    x0, #63, .Lfailed
    ldr     x0, =0x1234567890abcdef
    subs    w19, w19, #1
    b.ne    .Lsample
    mov     w0, #0
    b       .Lreturn
.Lfailed:
    mov     w0, #1
.Lreturn:
    ldp     x19, x30, [sp], #48
    ret
    .size   chaos_run, .-chaos_run

    .section .note.GNU-stack,"",%progbits
