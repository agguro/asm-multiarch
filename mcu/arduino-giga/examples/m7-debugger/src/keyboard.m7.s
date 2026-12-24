@ =============================================================================
@ M7: handle raw USB boot-keyboard usages, no layout-dependent characters.
@ Application state and key de-duplication are entirely GNU-as.
@ =============================================================================
.include "include/cortex.m7.inc"
.include "include/draw.inc"
.include "include/debug.inc"

.equ KEY_F5,      0x3e
.equ KEY_F6,      0x3f
.equ KEY_SPACE,   0x2c
.equ KEY_F10,     0x43
.equ KEY_RESUME,  1
.equ KEY_PAUSE,   2
.equ KEY_TOGGLE,  4
.equ KEY_STEP,    8

.section .bss.debug_keys, "aw", %nobits
.balign 4
held_keys: .space 4

.section .text.debug_key_report, "ax", %progbits
.global debug_key_report
.type debug_key_report, %function
.thumb_func
debug_key_report:
    push    {r4, lr}
    movs    r1, #0
    movs    r2, #6
.Lscan:
    ldrb    r3, [r0], #1
    cmp     r3, #1
    blo     .Lnext
    cmp     r3, #3
    bls     .Ldone                 @ ignore an entire rollover/error report
    cmp     r3, #KEY_F5
    it      eq
    orreq   r1, r1, #KEY_RESUME
    cmp     r3, #KEY_F6
    it      eq
    orreq   r1, r1, #KEY_PAUSE
    cmp     r3, #KEY_SPACE
    it      eq
    orreq   r1, r1, #KEY_TOGGLE
    cmp     r3, #KEY_F10
    it      eq
    orreq   r1, r1, #KEY_STEP
.Lnext:
    subs    r2, #1
    bne     .Lscan
    ldr     r4, =held_keys
    ldr     r0, [r4]
    bic     r2, r1, r0              @ newly pressed, not merely held
    str     r1, [r4]
    cmp     r2, #0
    beq     .Ldone

    @ Explicit pause wins simultaneous presses; then resume, then toggle.
    ldr     r4, =DEBUG_MAILBOX
    ldr     r1, [r4, #DEBUG_STATE]
    tst     r2, #KEY_PAUSE
    bne     .Lpause
    tst     r2, #KEY_RESUME
    bne     .Lresume
    tst     r2, #KEY_TOGGLE
    bne     .Ltoggle
    @ F10 queues one instruction only while paused.
    cmp     r1, #DEBUG_PAUSED
    bne     .Ldone
    ldr     r0, =debug_steps
    ldr     r1, [r0]
    cmp     r1, #DEBUG_STEP_MAX
    bhs     .Ldone
    adds    r1, #1
    str     r1, [r0]
    b       .Ldone
.Ltoggle:
    eor     r0, r1, #1
    b       .Lpublish
.Lpause:
    movs    r0, #DEBUG_PAUSED
    b       .Lpublish
.Lresume:
    movs    r0, #DEBUG_RUNNING
.Lpublish:
    ldr     r2, =debug_steps
    movs    r3, #0
    str     r3, [r2]               @ explicit state changes cancel queued steps
    cmp     r0, r1
    beq     .Ldone
    str     r0, [r4, #DEBUG_STATE]
    add     r0, r4, #DEBUG_SEQ
    movs    r1, #32
    ldr     r2, =DRAW_CLEAN
    bl      debug_cache
.Ldone:
    pop     {r4, pc}
.size debug_key_report, .-debug_key_report
.ltorg

.global debug_key_reset
.type debug_key_reset, %function
.thumb_func
debug_key_reset:
    ldr     r0, =held_keys
    movs    r1, #0
    str     r1, [r0]
    bx      lr
.size debug_key_reset, .-debug_key_reset
.ltorg
