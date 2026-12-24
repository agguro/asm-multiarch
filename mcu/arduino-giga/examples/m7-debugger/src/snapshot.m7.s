@ =============================================================================
@ Cooperative thread-mode register snapshot. No debug-port access.
@ All r0-r12, LR and APSR flags are restored before returning.
@ PC is the completed demo instruction, 8 bytes before saved LR.
@ The call site must be a 32-bit demo instruction followed by BL.
@ Intended for an instrumented, privileged M7 thread, not an exception handler.
@ =============================================================================
.include "include/cortex.m7.inc"
.include "include/draw.inc"
.include "include/debug.inc"

.section .text.debug_snapshot, "ax", %progbits
.global debug_snapshot
.type debug_snapshot, %function
.thumb_func
debug_snapshot:
.Lcapture:
    stmdb   sp!, {r0-r12, lr}       @ 56 bytes; does not change APSR
    mrs     r0, xpsr
    mrs     r1, msp
    mrs     r2, psp
    mrs     r3, control
    mrs     r4, primask
    mrs     r5, basepri
    mrs     r6, faultmask
    add.w   r7, sp, #56             @ SP before any snapshot pushes
    tst     r3, #2                  @ CONTROL.SPSEL in thread mode
    ite     eq
    moveq   r1, r7
    movne   r2, r7
    push    {r0-r7}                 @ 32 bytes, original APSR at [sp]

    @ M4 owns ACK; invalidate only its separate cache line.
    ldr     r4, =DEBUG_MAILBOX
    add     r0, r4, #DEBUG_ACK
    movs    r1, #32
    ldr     r2, =DRAW_INVALIDATE
    bl      debug_cache
    ldr     r5, [r4, #DEBUG_SEQ]
    ldr     r0, [r4, #DEBUG_ACK]
    cmp     r0, r5
    bne     .Lrestore               @ never overwrite an unconsumed snapshot

    @ Copy the original r0-r12 from the saved register frame.
    add     r6, sp, #32
    add     r7, r4, #DEBUG_DATA
    movs    r3, #13
.Lcopy_gpr:
    ldr     r0, [r6], #4
    str     r0, [r7], #4
    subs    r3, #1
    bne     .Lcopy_gpr
    ldr     r0, [sp, #28]           @ original SP
    str     r0, [r7], #4
    ldr     r0, [sp, #84]           @ saved LR (13 * 4 + 32)
    str     r0, [r7], #4
    bic     r0, r0, #1              @ LR already loaded above
    sub     r0, r0, #8             @ 4-byte demo instruction + 4-byte BL
    str     r0, [r7], #4

    @ Copy xPSR, MSP, PSP, CONTROL, PRIMASK, BASEPRI, FAULTMASK.
    mov     r6, sp
    movs    r3, #7
.Lcopy_special:
    ldr     r0, [r6], #4
    str     r0, [r7], #4
    subs    r3, #1
    bne     .Lcopy_special

    @ Clean data before publishing a new sequence on its own cache line.
    add     r0, r4, #DEBUG_DATA
    movs    r1, #DEBUG_BYTES
    ldr     r2, =DRAW_CLEAN
    bl      debug_cache
    adds    r5, #1
    it      eq
    moveq   r5, #1
    str     r5, [r4, #DEBUG_SEQ]
    add     r0, r4, #DEBUG_SEQ
    movs    r1, #32
    ldr     r2, =DRAW_CLEAN
    bl      debug_cache

.Lrestore:
    ldr     r0, [sp]
    msr     APSR_nzcvqg, r0
    add.w   sp, sp, #32
    ldmia   sp!, {r0-r12, lr}
    bx      lr
.size debug_snapshot, .-debug_snapshot
.ltorg
