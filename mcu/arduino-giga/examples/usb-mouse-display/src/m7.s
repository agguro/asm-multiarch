@ =============================================================================
@ USB mouse display: M7 display handover and relative HID report relay.
@ SPDX-License-Identifier: Apache-2.0
@ =============================================================================
.include "include/cortex.m7.inc"
.include "include/stm32h747.inc"
.include "include/draw.inc"
.include "include/mouse.inc"

.section .bss.mouse, "aw", %nobits
.balign 8
display:      .space 256
mouse_ready:  .space 4

.section .text.setup, "ax", %progbits
.global setup
.type setup, %function
.thumb_func
setup:
    push    {r4-r8, lr}

    @ Initialize the same tested display driver used by hello-world.
    ldr     r0, =display
    bl      _ZN15GigaDisplay_GFXC1Ev
    ldr     r0, =display
    bl      _ZN15GigaDisplay_GFX5beginEv

    @ Obtain actual native RGB565 framebuffer and dimensions.
    bl      _Z24dsi_getActiveFrameBufferv
    mov     r4, r0
    bl      _Z19dsi_getDisplayXSizev
    mov     r6, r0
    bl      _Z19dsi_getDisplayYSizev
    mov     r7, r0

    @ Only the two supported GIGA display geometries are accepted.
    cmp     r6, #480
    bne     .Lnative_landscape
    cmp     r7, #800
    bne     .Linvalid
    b       .Ldimensions_ok
.Lnative_landscape:
    cmp     r6, #800
    bne     .Linvalid
    cmp     r7, #480
    bne     .Linvalid

.Ldimensions_ok:
    @ Native row pitch = width * 2. Require word-aligned storage
    @ for the full-screen clear.
    tst     r4, #3
    bne     .Linvalid
    lsls    r5, r6, #1
    mul     r1, r5, r7
    adds    r2, r4, r1
    bcs     .Linvalid

    @ Validate the entire framebuffer against external SDRAM.
    ldr     r0, =0x60000000
    ldr     r3, =0x60800000
    cmp     r4, r0
    blo     .Linvalid
    cmp     r4, r3
    blo     .Lcheck_end
    ldr     r0, =0xc0000000
    ldr     r3, =0xc0800000
    cmp     r4, r0
    blo     .Linvalid
    cmp     r4, r3
    bhs     .Linvalid
.Lcheck_end:
    cmp     r2, r3
    bhi     .Linvalid

    @ Black background: clear every RGB565 pixel.
    mov     r0, r4
    movs    r3, #0
.Lclear:
    str     r3, [r0], #4
    cmp     r0, r2
    blo     .Lclear

    @ Transfer ownership: no M7 framebuffer access after this point.
    mov     r0, r4
    ldr     r1, =DRAW_FRAME
    ldr     r2, =DRAW_CLEAN_INVALIDATE
    bl      mouse_cache

    ldr     r0, =RCC_AHB2ENR
    ldr     r1, [r0]
    orr     r1, r1, #RCC_D2_SRAM_ENABLE
    str     r1, [r0]
    ldr     r1, [r0]
    dsb     sy

    ldr     r8, =MOUSE_MAILBOX
    mov     r0, r8
    movs    r1, #48
    movs    r2, #0
.Lzero_mailbox:
    str     r2, [r0], #4
    subs    r1, #1
    bne     .Lzero_mailbox
    str     r4, [r8, #MOUSE_FB]
    str     r6, [r8, #MOUSE_WIDTH]
    str     r7, [r8, #MOUSE_HEIGHT]
    ldr     r1, =MOUSE_MAGIC
    str     r1, [r8]
    mov     r0, r8
    movs    r1, #192
    ldr     r2, =DRAW_CLEAN
    bl      mouse_cache
    bl      boot_m4
    ldr     r0, =mouse_ready
    movs    r1, #1
    str     r1, [r0]
    bl      mouse_begin
.Linvalid:
    pop     {r4-r8, pc}
.size setup, .-setup
.ltorg

@ Arduino loop drains mouse reports. All cursor geometry runs on M4.
.section .text.loop, "ax", %progbits
.global loop
.type loop, %function
.thumb_func
loop:
    ldr     r0, =mouse_ready
    ldr     r0, [r0]
    cbz     r0, .Lexit
    b       mouse_poll
.Lexit:
    bx      lr
.size loop, .-loop
.ltorg

@ r0=HID_MOUSE_Info_TypeDef (x,y,buttons[3], wheel, 6 bytes).
@ Return zero on acknowledged render; nonzero disables relay until reset.
.global mouse_event
.type mouse_event, %function
.thumb_func
mouse_event:
    push    {r4-r8, lr}
    ldr     r1, =mouse_ready
    ldr     r1, [r1]
    cmp     r1, #0
    beq     .Lsend_error
    ldr     r4, =MOUSE_MAILBOX
    ldrsb   r1, [r0]               @ signed 8-bit relative x
    str     r1, [r4, #MOUSE_DX]
    ldrsb   r1, [r0, #1]           @ signed 8-bit relative y
    str     r1, [r4, #MOUSE_DY]
    ldrb    r1, [r0, #2]
    and     r1, r1, #1
    ldrb    r2, [r0, #3]
    and     r2, r2, #1
    orr     r1, r1, r2, lsl #1
    ldrb    r2, [r0, #4]
    and     r2, r2, #1
    orr     r1, r1, r2, lsl #2
    str     r1, [r4, #MOUSE_BUTTONS]
    ldrsb   r1, [r0, #5]
    str     r1, [r4, #MOUSE_WHEEL]

    ldr     r5, [r4, #MOUSE_SEQ]
    adds    r5, #1
    it      eq
    moveq   r5, #1
    str     r5, [r4, #MOUSE_SEQ]
    add     r0, r4, #MOUSE_SEQ
    movs    r1, #32
    ldr     r2, =DRAW_CLEAN
    bl      mouse_cache
    bl      millis
    mov     r6, r0
    movw    r7, #1000
.Lwait_ack:
    add     r0, r4, #MOUSE_ACK
    movs    r1, #32
    ldr     r2, =DRAW_INVALIDATE
    bl      mouse_cache
    ldr     r0, [r4, #MOUSE_ACK]
    cmp     r0, r5
    beq     .Lsend_ok
    bl      millis
    subs    r0, r0, r6
    cmp     r0, r7
    blo     .Lwait_ack
    ldr     r0, =mouse_ready
    movs    r1, #0
    str     r1, [r0]
.Lsend_error:
    movs    r0, #1
    pop     {r4-r8, pc}
.Lsend_ok:
    movs    r0, #0
    pop     {r4-r8, pc}
.size mouse_event, .-mouse_event
.ltorg

@ r0=start, r1=bytes, r2=SCB cache operation.
.type mouse_cache, %function
.thumb_func
mouse_cache:
    dsb     sy
    ldr     r3, =DRAW_CCR
    ldr     r3, [r3]
    tst     r3, #0x10000
    beq     .Lcache_done
    add     r1, r1, r0
    adds    r1, #31
    bic     r1, r1, #31
    bic     r0, r0, #31
.Lcache:
    cmp     r0, r1
    bhs     .Lcache_done
    str     r0, [r2]
    adds    r0, #32
    b       .Lcache
.Lcache_done:
    dsb     sy
    isb
    bx      lr
.size mouse_cache, .-mouse_cache
.ltorg

