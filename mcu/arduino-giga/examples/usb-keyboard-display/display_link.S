/* SPDX-License-Identifier: Apache-2.0
 * M7 display handover and command mailbox, adapted from m4-draw/src/m7.s.
 * M4 remains the only framebuffer writer after initialization.
 */
#include "cortex.m7.inc"
#include "stm32h747.inc"
#include "draw.inc"

.section .bss.draw, "aw", %nobits
.balign 8
display:      .space 256
draw_ready:   .space 4

.section .text.keyboard_display_init, "ax", %progbits
.global keyboard_display_init
.type keyboard_display_init, %function
.thumb_func
keyboard_display_init:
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
    bl      draw_cache

    ldr     r0, =RCC_AHB2ENR
    ldr     r1, [r0]
    orr     r1, r1, #RCC_D2_SRAM_ENABLE
    str     r1, [r0]
    ldr     r1, [r0]
    dsb     sy

    ldr     r8, =DRAW_MAILBOX
    mov     r0, r8
    movs    r1, #48
    movs    r2, #0
.Lzero_mailbox:
    str     r2, [r0], #4
    subs    r1, #1
    bne     .Lzero_mailbox
    str     r4, [r8, #DRAW_FB]
    str     r6, [r8, #DRAW_WIDTH]
    str     r7, [r8, #DRAW_HEIGHT]
    ldr     r1, =DRAW_MAGIC
    str     r1, [r8]
    mov     r0, r8
    movs    r1, #192
    ldr     r2, =DRAW_CLEAN
    bl      draw_cache
    bl      boot_m4
    ldr     r0, =draw_ready
    movs    r1, #1
    str     r1, [r0]
    movs    r0, #0
    pop     {r4-r8, pc}
.Linvalid:
    movs    r0, #1
    pop     {r4-r8, pc}
.size keyboard_display_init, .-keyboard_display_init
.ltorg

@ r0=command, r1=length. Return M4 status or 2 on timeout.
.global draw_relay
.type draw_relay, %function
.thumb_func
draw_relay:
    push    {r4-r8, lr}
    cmp     r1, #1
    blo     .Lrelay_invalid
    cmp     r1, #DRAW_MAX
    bhs     .Lrelay_invalid
    ldr     r2, =draw_ready
    ldr     r2, [r2]
    cmp     r2, #0
    beq     .Lrelay_invalid
    ldr     r4, =DRAW_MAILBOX
    mov     r5, r1
    add     r2, r4, #DRAW_COMMAND
    adds    r1, #1
.Lcopy:
    ldrb    r3, [r0], #1
    strb    r3, [r2], #1
    subs    r1, #1
    bne     .Lcopy
    add     r0, r4, #DRAW_COMMAND
    movs    r1, #DRAW_MAX
    ldr     r2, =DRAW_CLEAN
    bl      draw_cache
    str     r5, [r4, #DRAW_LENGTH]
    add     r0, r4, #DRAW_REQUEST
    movs    r1, #32
    ldr     r2, =DRAW_CLEAN
    bl      draw_cache
    ldr     r6, [r4, #DRAW_REQUEST]
    adds    r6, #1
    it      eq
    moveq   r6, #1
    str     r6, [r4, #DRAW_REQUEST]
    add     r0, r4, #DRAW_REQUEST
    movs    r1, #32
    ldr     r2, =DRAW_CLEAN
    bl      draw_cache
    bl      millis
    mov     r7, r0
    movw    r8, #15000
.Lwait:
    add     r0, r4, #DRAW_RESPONSE
    movs    r1, #32
    ldr     r2, =DRAW_INVALIDATE
    bl      draw_cache
    ldr     r0, [r4, #DRAW_RESPONSE]
    cmp     r0, r6
    beq     .Lreceived
    bl      millis
    subs    r0, r0, r7
    cmp     r0, r8
    blo     .Lwait
    ldr     r0, =draw_ready
    movs    r1, #0
    str     r1, [r0]                @ no further write until reset
    movs    r0, #2
    pop     {r4-r8, pc}
.Lreceived:
    dmb     sy
    ldr     r0, [r4, #DRAW_STATUS]
    pop     {r4-r8, pc}
.Lrelay_invalid:
    movs    r0, #1
    pop     {r4-r8, pc}
.size draw_relay, .-draw_relay
.ltorg

@ r0=start, r1=bytes, r2=SCB cache operation.
.type draw_cache, %function
.thumb_func
draw_cache:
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
.size draw_cache, .-draw_cache
.ltorg

