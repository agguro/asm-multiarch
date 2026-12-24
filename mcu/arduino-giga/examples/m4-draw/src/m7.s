@ ============================================================
@ SPDX-License-Identifier: Apache-2.0
@ Cortex-M7: initialize the panel and relay USB text to M4.
@ ============================================================
.include "include/cortex.m7.inc"
.include "include/stm32h747.inc"
.include "include/draw.inc"

.section .bss.draw, "aw", %nobits
.balign 8
display:      .space 256
draw_ready:   .space 4
draw_length:  .space 4
draw_overflow:.space 4
draw_buffer:  .space DRAW_MAX

.section .rodata.draw, "a", %progbits
ok_text:      .ascii "OK\r\n"
err_text:     .ascii "ERR\r\n"
timeout_text: .ascii "ERR timeout\r\n"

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
    ldr     r4, =_SerialUSB
    mov     r0, r4
    bl      _ZN7arduino9USBSerial9availableEv
    cmp     r0, #0
    ble     .Lexit
    mov     r0, r4
    bl      _ZN7arduino9USBSerial4readEv
    cmp     r0, #0
    blt     .Lexit
    mov     r5, r0
    ldr     r6, =draw_length
    ldr     r7, [r6]
    ldr     r8, =draw_overflow
    cmp     r5, #13
    beq     .Lfinish
    cmp     r5, #10
    beq     .Lfinish
    ldr     r0, [r8]
    cmp     r0, #0
    bne     .Lexit
    cmp     r5, #8
    beq     .Lbackspace
    cmp     r5, #127
    beq     .Lbackspace
    cmp     r5, #32
    blo     .Loverflow
    cmp     r5, #126
    bhi     .Loverflow
    cmp     r7, #(DRAW_MAX - 1)
    bhs     .Loverflow
    ldr     r0, =draw_buffer
    strb    r5, [r0, r7]
    adds    r7, #1
    str     r7, [r6]
    b       .Lexit
.Lbackspace:
    cmp     r7, #0
    beq     .Lexit
    subs    r7, #1
    str     r7, [r6]
    b       .Lexit
.Loverflow:
    movs    r0, #1
    str     r0, [r8]
    b       .Lexit
.Lfinish:
    ldr     r0, [r8]
    orrs    r1, r0, r7
    beq     .Lexit                 @ ignore empty CR/LF
    movs    r1, #0
    str     r1, [r6]
    str     r1, [r8]
    cmp     r0, #0
    bne     .Lerr
    ldr     r0, =draw_ready
    ldr     r0, [r0]
    cmp     r0, #0
    beq     .Lerr
    ldr     r0, =draw_buffer
    strb    r1, [r0, r7]
    mov     r1, r7
    bl      draw_relay
    cmp     r0, #0
    beq     .Lok
    cmp     r0, #2
    bne     .Lerr
    ldr     r1, =timeout_text
    movs    r2, #13
    b       .Lreply
.Lerr:
    ldr     r1, =err_text
    movs    r2, #5
    b       .Lreply
.Lok:
    ldr     r1, =ok_text
    movs    r2, #4
.Lreply:
    mov     r0, r4
    bl      _ZN7arduino9USBSerial5writeEPKhj
.Lexit:
    pop     {r4-r8, pc}
.size loop, .-loop
.ltorg

@ r0=command, r1=length. Return M4 status or 2 on timeout.
.type draw_relay, %function
.thumb_func
draw_relay:
    push    {r4-r8, lr}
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

