@ =============================================================================
@ Cortex-M4 reads coherent M7 snapshots, formats hex and renders a monitor.
@ All graphics are provided by the existing GNU-as m4-draw primitives.
@ =============================================================================
.include "include/cortex.m4.inc"
.include "include/debug.inc"

.section .text.main, "ax", %progbits
.global main
.type main, %function
.thumb_func
main:
    ldr     r4, =DEBUG_MAILBOX
    ldr     r5, =DEBUG_MAGIC
.Lready:
    ldr     r0, [r4]
    cmp     r0, r5
    bne     .Lready
    dmb     sy
    @ Validate the geometry and bounds before drawing anything.
    ldr     r0, [r4, #DEBUG_WIDTH]
    ldr     r1, [r4, #DEBUG_HEIGHT]
    cmp     r0, #800
    bne     .Lportrait
    cmp     r1, #480
    bne     .Lidle
    b       .Lbounds
.Lportrait:
    cmp     r0, #480
    bne     .Lidle
    cmp     r1, #800
    bne     .Lidle
.Lbounds:
    ldr     r0, [r4, #DEBUG_FB]
    tst     r0, #3
    bne     .Lidle
    ldr     r1, =768000
    adds    r2, r0, r1
    bcs     .Lidle
    ldr     r1, =0x60000000
    cmp     r0, r1
    blo     .Lidle
    ldr     r1, =0x60800000
    cmp     r0, r1
    blo     .Lend
    ldr     r1, =0xc0000000
    cmp     r0, r1
    blo     .Lidle
    ldr     r1, =0xc0800000
    cmp     r0, r1
    bhs     .Lidle
.Lend:
    cmp     r2, r1
    bhi     .Lidle

    bl      debug_layout
    movs    r5, #0
    mvn     r7, #0
.Lwait:
    ldr     r0, [r4, #DEBUG_STATE]
    cmp     r0, r7
    beq     .Lcheck_seq
    mov     r7, r0
    bl      debug_run_status
.Lcheck_seq:
    ldr     r6, [r4, #DEBUG_SEQ]
    cmp     r6, r5
    beq     .Lwait
    dmb     sy
    add     r0, r4, #DEBUG_DATA
    ldr     r1, =snapshot
    movs    r2, #DEBUG_WORDS
.Lcopy:
    ldr     r3, [r0], #4
    str     r3, [r1], #4
    subs    r2, #1
    bne     .Lcopy
    str     r6, [r1]                @ 24th entry: snapshot sequence
    dmb     sy
    str     r6, [r4, #DEBUG_ACK]
    dsb     sy
    mov     r5, r6
    bl      debug_refresh
    b       .Lwait
.Lidle:
    wfi
    b       .Lidle
.size main, .-main
.ltorg

@ r0=x, r1=y, r2=scale, r3=string, r12=RGB565 colour.
.type debug_label, %function
.thumb_func
debug_label:
    push    {r4, lr}
    ldr     r4, =draw_color
    str     r12, [r4]
    ldr     r4, =draw_points
    stmia   r4, {r0-r3}
    bl      draw_cmd_text
    pop     {r4, pc}
.size debug_label, .-debug_label
.ltorg

@ Clear rectangle in logical coordinates, inclusive.
.type debug_erase, %function
.thumb_func
debug_erase:
    push    {r4, lr}
    ldr     r4, =draw_points
    stmia   r4, {r0-r3}
    ldr     r4, =draw_color
    movs    r0, #0
    str     r0, [r4]
    bl      draw_cmd_fillrect
    pop     {r4, pc}
.size debug_erase, .-debug_erase
.ltorg

@ r0=register index 0..23. Return r0=x (label), r1=y.
.type debug_position, %function
.thumb_func
debug_position:
    mov     r1, r0
    movs    r0, #24
    cmp     r1, #12
    blo     .Lrow
    subs    r1, #12
    movw    r0, #424
.Lrow:
    movs    r2, #30
    mul     r1, r1, r2
    adds    r1, #62
    bx      lr
.size debug_position, .-debug_position

.type debug_layout, %function
.thumb_func
debug_layout:
    push    {r4-r6, lr}
    movs    r0, #24
    movs    r1, #12
    movs    r2, #DEBUG_SCALE
    ldr     r3, =title
    movw    r12, #0x07ff
    bl      debug_label
    movs    r0, #24
    movs    r1, #36
    movs    r2, #DEBUG_SCALE
    ldr     r3, =controls
    movw    r12, #0xffff
    bl      debug_label
    movs    r4, #0
    ldr     r5, =labels
.Lstatic:
    mov     r0, r4
    bl      debug_position
    movs    r2, #DEBUG_SCALE
    ldr     r3, [r5, r4, lsl #2]
    movw    r12, #0xffff
    bl      debug_label
    adds    r4, #1
    cmp     r4, #24
    blo     .Lstatic
    movs    r0, #24
    movw    r1, #438
    movs    r2, #DEBUG_SCALE
    ldr     r3, =waiting
    movw    r12, #0xffe0
    bl      debug_label
    pop     {r4-r6, pc}
.size debug_layout, .-debug_layout
.ltorg

@ State is independent of the snapshot sequence; update even while paused.
.type debug_run_status, %function
.thumb_func
debug_run_status:
    push    {r4-r6, lr}
    mov     r4, r0
    movw    r0, #600
    movs    r1, #12
    movw    r2, #695
    movs    r3, #25
    bl      debug_erase
    movw    r0, #600
    movs    r1, #12
    movs    r2, #DEBUG_SCALE
    cmp     r4, #DEBUG_PAUSED
    beq     .Lpaused_status
    ldr     r3, =running
    movw    r12, #0x07e0
    b       .Lstate_label
.Lpaused_status:
    ldr     r3, =paused
    movw    r12, #0xffe0
.Lstate_label:
    bl      debug_label
    pop     {r4-r6, pc}
.size debug_run_status, .-debug_run_status
.ltorg

@ r0=value, r1=9-byte destination. Fixed-width uppercase hexadecimal.
.global debug_hex
.type debug_hex, %function
.thumb_func
debug_hex:
    movs    r2, #8
.Lhex:
    lsrs    r3, r0, #28
    cmp     r3, #9
    ite     hi
    addhi   r3, #'A'-10
    addls   r3, #'0'
    strb    r3, [r1], #1
    lsls    r0, #4
    subs    r2, #1
    bne     .Lhex
    strb    r2, [r1]
    bx      lr
.size debug_hex, .-debug_hex

.type debug_refresh, %function
.thumb_func
debug_refresh:
    push    {r4-r8, lr}
    movs    r4, #0
    ldr     r5, =snapshot
.Lvalue:
    mov     r0, r4
    bl      debug_position
    add     r6, r0, #108            @ nine 12-pixel label columns
    mov     r7, r1
    mov     r0, r6
    add     r2, r6, #95
    add     r3, r7, #13
    bl      debug_erase
    ldr     r0, [r5, r4, lsl #2]
    ldr     r1, =hex_buffer
    bl      debug_hex
    mov     r0, r6
    mov     r1, r7
    movs    r2, #DEBUG_SCALE
    ldr     r3, =hex_buffer
    movw    r12, #0x07e0
    bl      debug_label
    adds    r4, #1
    cmp     r4, #24
    blo     .Lvalue

    @ Independent check of r1-r12 test patterns plus captured NZCV.
    ldr     r0, =0x11111111
    mov     r1, r0
    movs    r2, #1
.Lpattern:
    ldr     r3, [r5, r2, lsl #2]
    cmp     r3, r1
    bne     .Lfail
    add     r1, r1, r0
    adds    r2, #1
    cmp     r2, #13
    blo     .Lpattern
    ldr     r0, [r5, #(DEBUG_XPSR * 4)]
    lsrs    r0, #28
    cmp     r0, #6
    bne     .Lfail
    ldr     r8, =pattern_ok
    movw    r4, #0x07e0
    b       .Lstatus
.Lfail:
    ldr     r8, =pattern_fail
    movw    r4, #0xf800
.Lstatus:
    movs    r0, #24
    movw    r1, #438
    movw    r2, #775
    movw    r3, #451
    bl      debug_erase
    movs    r0, #24
    movw    r1, #438
    movs    r2, #DEBUG_SCALE
    mov     r3, r8
    mov     r12, r4
    bl      debug_label
    pop     {r4-r8, pc}
.size debug_refresh, .-debug_refresh
.ltorg

.section .rodata.debug, "a", %progbits
title:        .asciz "M7 REGISTER MONITOR"
controls:     .asciz "F6 PAUSE  F5 RESUME  F10 STEP  SPACE TOGGLE"
running:      .asciz "RUNNING"
paused:       .asciz "PAUSED"
waiting:      .asciz "WAITING FOR M7"
pattern_ok:   .asciz "REGISTER PATTERN PASS"
pattern_fail: .asciz "REGISTER PATTERN FAIL"
.balign 4
labels:
    .word r0_label, r1_label, r2_label, r3_label, r4_label, r5_label
    .word r6_label, r7_label, r8_label, r9_label, r10_label, r11_label
    .word r12_label, sp_label, lr_label, pc_label, xpsr_label, msp_label
    .word psp_label, control_label, primask_label, basepri_label, faultmask_label, seq_label
r0_label:       .asciz "R0"
r1_label:       .asciz "R1"
r2_label:       .asciz "R2"
r3_label:       .asciz "R3"
r4_label:       .asciz "R4"
r5_label:       .asciz "R5"
r6_label:       .asciz "R6"
r7_label:       .asciz "R7"
r8_label:       .asciz "R8"
r9_label:       .asciz "R9"
r10_label:      .asciz "R10"
r11_label:      .asciz "R11"
r12_label:      .asciz "R12"
sp_label:       .asciz "SP"
lr_label:       .asciz "LR"
pc_label:       .asciz "PC"
xpsr_label:     .asciz "XPSR"
msp_label:      .asciz "MSP"
psp_label:      .asciz "PSP"
control_label:  .asciz "CONTROL"
primask_label:  .asciz "PRIMASK"
basepri_label:  .asciz "BASEPRI"
faultmask_label:.asciz "FAULTMASK"
seq_label:      .asciz "SEQ"

.section .bss.debug, "aw", %nobits
.balign 4
snapshot:    .space (DEBUG_WORDS+1)*4
hex_buffer:  .space 9
