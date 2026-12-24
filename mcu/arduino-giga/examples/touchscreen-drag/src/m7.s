@ =============================================================================
@ GT911 touchscreen: M7 display handover and I2C polling.
@ SPDX-License-Identifier: Apache-2.0
@ =============================================================================
.include "include/cortex.m7.inc"
.include "include/stm32h747.inc"
.include "include/draw.inc"
.include "include/touch.inc"

.section .bss.touch, "aw", %nobits
.balign 8
display:      .space 256
touch_ready:  .space 4
touch_variant:.space 4
raw_sample:   .space 8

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
    bl      touch_cache

    ldr     r0, =RCC_AHB2ENR
    ldr     r1, [r0]
    orr     r1, r1, #RCC_D2_SRAM_ENABLE
    str     r1, [r0]
    ldr     r1, [r0]
    dsb     sy

    ldr     r8, =TOUCH_MAILBOX
    mov     r0, r8
    movs    r1, #48
    movs    r2, #0
.Lzero_mailbox:
    str     r2, [r0], #4
    subs    r1, #1
    bne     .Lzero_mailbox
    str     r4, [r8, #TOUCH_FB]
    str     r6, [r8, #TOUCH_WIDTH]
    str     r7, [r8, #TOUCH_HEIGHT]

    @ Initialize GT911 before publishing the initial M4 screen.
    bl      touch_bus_init
    movw    r0, #GT911_SWITCH1
    ldr     r1, =raw_sample
    movs    r2, #1
    bl      touch_read
    str     r0, [r8, #TOUCH_INIT]
    cbz     r0, .Linit_complete
    ldr     r1, =touch_ready
    str     r0, [r1]
    ldr     r1, =raw_sample
    ldrb    r0, [r1]
    and     r0, r0, #GT911_ORIGINAL
    ldr     r1, =touch_variant
    str     r0, [r1]
.Linit_complete:
    ldr     r1, =TOUCH_MAGIC
    str     r1, [r8]
    mov     r0, r8
    movs    r1, #192
    ldr     r2, =DRAW_CLEAN
    bl      touch_cache
    bl      boot_m4
.Linvalid:
    pop     {r4-r8, pc}
.size setup, .-setup
.ltorg

.section .text.loop, "ax", %progbits
.global loop
.type loop, %function
.thumb_func
loop:
    push    {r4-r8, lr}
    ldr     r0, =touch_ready
    ldr     r0, [r0]
    cmp     r0, #0
    beq     .Lsleep
    ldr     r4, =raw_sample
    movw    r0, #GT911_STATUS
    mov     r1, r4
    movs    r2, #1
    bl      touch_read
    cmp     r0, #0
    beq     .Lsleep
    ldrb    r0, [r4]
    tst     r0, #GT911_READY
    beq     .Lsleep             @ no new report is NOT a finger release
    and     r5, r0, #15
    movs    r6, #0
    movs    r7, #0
    cmp     r5, #1
    bne     .Lclear_status     @ zero=release, multi-contact cancels drag
    movw    r0, #GT911_POINT1
    mov     r1, r4
    movs    r2, #8
    bl      touch_read
    cmp     r0, #0
    beq     .Lsleep
    ldrb    r6, [r4, #1]
    ldrb    r0, [r4, #2]
    orr     r6, r6, r0, lsl #8
    ldrb    r7, [r4, #3]
    ldrb    r0, [r4, #4]
    orr     r7, r7, r0, lsl #8

    @ Original panel: raw landscape. Alternate panel: raw portrait.
    ldr     r0, =touch_variant
    ldr     r0, [r0]
    cbnz    r0, .Lmapped
    mov     r0, r6
    mov     r6, r7
    movw    r7, #479
    subs    r7, r7, r0
.Lmapped:
    @ Reject out-of-range reports instead of manufacturing a hit.
    cmp     r6, #800
    bhs     .Lbad_point
    cmp     r7, #480
    blo     .Lclear_status
.Lbad_point:
    movs    r5, #2             @ block until explicit release
.Lclear_status:
    bl      touch_clear_status
    cmp     r0, #0
    beq     .Lsleep
    mov     r0, r5
    mov     r1, r6
    mov     r2, r7
    bl      touch_publish
.Lsleep:
    movs    r0, #8
    bl      delay
    pop     {r4-r8, pc}
.size loop, .-loop
.ltorg

@ r0=count, r1=x, r2=y. Wait for M4 before reusing request cache line.
.section .text.touch_publish, "ax", %progbits
.global touch_publish
.type touch_publish, %function
.thumb_func
touch_publish:
    push    {r4-r8, lr}
    ldr     r4, =TOUCH_MAILBOX
    str     r0, [r4, #TOUCH_COUNT]
    str     r1, [r4, #TOUCH_X]
    str     r2, [r4, #TOUCH_Y]
    ldr     r5, [r4, #TOUCH_SEQ]
    adds    r5, #1
    it      eq
    moveq   r5, #1
    str     r5, [r4, #TOUCH_SEQ]
    add     r0, r4, #TOUCH_SEQ
    movs    r1, #32
    ldr     r2, =DRAW_CLEAN
    bl      touch_cache
    bl      millis
    mov     r6, r0
    movw    r7, #3000
.Lwait_ack:
    add     r0, r4, #TOUCH_ACK
    movs    r1, #32
    ldr     r2, =DRAW_INVALIDATE
    bl      touch_cache
    ldr     r0, [r4, #TOUCH_ACK]
    cmp     r0, r5
    beq     .Lpublished
    bl      millis
    subs    r0, r0, r6
    cmp     r0, r7
    blo     .Lwait_ack
    ldr     r0, =touch_ready
    movs    r1, #0
    str     r1, [r0]
.Lpublished:
    pop     {r4-r8, pc}
.size touch_publish, .-touch_publish
.ltorg
@ r0=start, r1=bytes, r2=SCB cache operation.
.type touch_cache, %function
.thumb_func
touch_cache:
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
.size touch_cache, .-touch_cache
.ltorg

