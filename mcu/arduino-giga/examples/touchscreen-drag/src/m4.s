@ =============================================================================
@ GT911 touch drag: M4 owns geometry and RGB565 graphics.
@ M4 is sole framebuffer writer; no laptop processing of coordinates.
@ =============================================================================
.include "include/cortex.m4.inc"
.include "include/touch.inc"

.section .text.main, "ax", %progbits
.global main
.type main, %function
.thumb_func
main:
    ldr     r4, =TOUCH_MAILBOX
    ldr     r5, =TOUCH_MAGIC
.Lready:
    ldr     r0, [r4]
    cmp     r0, r5
    bne     .Lready
    dmb     sy
    ldr     r0, [r4, #TOUCH_WIDTH]
    ldr     r1, [r4, #TOUCH_HEIGHT]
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
    ldr     r0, [r4, #TOUCH_FB]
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

    ldr     r5, =drag_state
    movs    r0, #TOUCH_START_X
    movw    r1, #TOUCH_START_Y
    str     r0, [r5, #DRAG_X]
    str     r1, [r5, #DRAG_Y]
    ldr     r2, [r4, #TOUCH_INIT]
    cmp     r2, #0
    ite     eq
    movweq  r2, #0xf800         @ red: touch controller initialization failed
    movwne  r2, #0x07ff         @ cyan: ready
    bl      touch_box
    movs    r6, #0
.Lwait:
    ldr     r7, [r4, #TOUCH_SEQ]
    cmp     r7, r6
    beq     .Lwait
    dmb     sy
    ldr     r8, [r5, #DRAG_X]   @ previous box origin
    ldr     r9, [r5, #DRAG_Y]
    mov     r0, r5
    ldr     r1, [r4, #TOUCH_COUNT]
    ldr     r2, [r4, #TOUCH_X]
    ldr     r3, [r4, #TOUCH_Y]
    bl      drag_step
    cbz     r0, .Lack
    mov     r0, r8
    mov     r1, r9
    movs    r2, #0
    bl      touch_box
    ldr     r0, [r5, #DRAG_X]
    ldr     r1, [r5, #DRAG_Y]
    movw    r2, #0x07ff
    bl      touch_box
.Lack:
    mov     r6, r7
    dsb     sy
    str     r7, [r4, #TOUCH_ACK]
    dsb     sy
    b       .Lwait
.Lidle:
    wfi
    b       .Lidle
.size main, .-main
.ltorg

@ r0=x r1=y r2=colour. Inclusive corners for the shared rasterizer.
.type touch_box, %function
.thumb_func
touch_box:
    push    {r4, lr}
    ldr     r4, =draw_color
    str     r2, [r4]
    add     r2, r0, #(TOUCH_SIZE-1)
    add     r3, r1, #(TOUCH_SIZE-1)
    ldr     r4, =draw_points
    stmia   r4, {r0-r3}
    bl      draw_cmd_fillrect
    pop     {r4, pc}
.size touch_box, .-touch_box
.ltorg

@ r0=state, r1=contacts, r2=x, r3=y.
@ Return 1 iff the block origin changed. No render needed on release.
.section .text.drag_step, "ax", %progbits
.global drag_step
.type drag_step, %function
.thumb_func
drag_step:
    push    {r4-r7, lr}
    cmp     r1, #0
    beq     .Lrelease
    cmp     r1, #1
    bne     .Lblock
    ldr     r4, [r0, #DRAG_MODE]
    cmp     r4, #DRAG_BLOCKED
    beq     .Lunchanged
    ldr     r5, [r0, #DRAG_X]
    ldr     r6, [r0, #DRAG_Y]
    cmp     r4, #DRAG_ACTIVE
    beq     .Lmove

    @ Capture only on first contact inside the box.
    subs    r2, r2, r5
    bmi     .Lblock
    cmp     r2, #TOUCH_SIZE
    bhs     .Lblock
    subs    r3, r3, r6
    bmi     .Lblock
    cmp     r3, #TOUCH_SIZE
    bhs     .Lblock
    str     r2, [r0, #DRAG_DX]
    str     r3, [r0, #DRAG_DY]
    movs    r4, #DRAG_ACTIVE
    str     r4, [r0, #DRAG_MODE]
    b       .Lunchanged

.Lmove:
    ldr     r4, [r0, #DRAG_DX]
    subs    r2, r2, r4
    it      mi
    movmi   r2, #0
    movw    r7, #TOUCH_MAX_X
    cmp     r2, r7
    it      hi
    movhi   r2, r7
    ldr     r4, [r0, #DRAG_DY]
    subs    r3, r3, r4
    it      mi
    movmi   r3, #0
    movw    r7, #TOUCH_MAX_Y
    cmp     r3, r7
    it      hi
    movhi   r3, r7
    cmp     r2, r5
    bne     .Lchanged
    cmp     r3, r6
    beq     .Lunchanged
.Lchanged:
    str     r2, [r0, #DRAG_X]
    str     r3, [r0, #DRAG_Y]
    movs    r0, #1
    pop     {r4-r7, pc}
.Lblock:
    movs    r4, #DRAG_BLOCKED
    str     r4, [r0, #DRAG_MODE]
    b       .Lunchanged
.Lrelease:
    movs    r4, #DRAG_IDLE
    str     r4, [r0, #DRAG_MODE]
.Lunchanged:
    movs    r0, #0
    pop     {r4-r7, pc}
.size drag_step, .-drag_step

.section .bss.touch_drag, "aw", %nobits
.balign 4
drag_state: .space 20
