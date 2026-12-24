// =============================================================================
// Project:      asm-linux-maintenance
// File:         seed.inc
// Author:       Roberto Aguas Guerreiro [agguro]
// Description:  Select a supplied seed or combine clock fields.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .equ    SYS_CLOCK_GETTIME, 113
    .equ    CLOCK_REALTIME, 0
    .section .bss
    .balign 8
seed:
    .skip   8
    .section .text
    .p2align 2
// x0 nonzero selects a fixed seed. Zero requests seconds XOR nanoseconds.
// Return the installed value, zero on clock failure. Clobbers x1 and x8.
    .global init_entropy
    .type   init_entropy, %function
init_entropy:
    cbnz    x0, .Lsave
    sub     sp, sp, #16
    mov     x1, sp
    mov     w0, #CLOCK_REALTIME
    mov     x8, #SYS_CLOCK_GETTIME
    svc     #0
    cbnz    x0, .Lfallback
    ldp     x0, x1, [sp]
    eor     x0, x0, x1
    b       .Lrelease
.Lfallback:
    mov     x0, #0
.Lrelease:
    add     sp, sp, #16
.Lsave:
    adr     x1, seed
    str     x0, [x1]
    ret
    .size   init_entropy, .-init_entropy
