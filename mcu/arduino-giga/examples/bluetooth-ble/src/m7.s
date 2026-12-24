@ =============================================================================
@ Bluetooth LE M7: display handover and GATT application.
@ =============================================================================
.include "include/cortex.m7.inc"
.include "include/stm32h747.inc"
.include "include/draw.inc"
.include "include/ble.inc"

.section .bss.ble, "aw", %nobits
.balign 8
display:      .space 256
ble_ready:  .space 4
ble_state:   .space 4
ble_count:   .space 4
ble_address: .space 20
ble_message: .space 24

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
    bl      ble_cache

    ldr     r0, =BLE_RCC_AHB4LPENR
    ldr     r1, [r0]
    orr     r1, r1, #BLE_SRAM4LPEN
    str     r1, [r0]
    ldr     r1, [r0]
    dsb     sy

    ldr     r8, =BLE_MAILBOX
    mov     r0, r8
    movs    r1, #48
    movs    r2, #0
.Lzero_mailbox:
    str     r2, [r0], #4
    subs    r1, #1
    bne     .Lzero_mailbox
    str     r4, [r8, #BLE_FB]
    str     r6, [r8, #BLE_WIDTH]
    str     r7, [r8, #BLE_HEIGHT]
    ldr     r1, =BLE_MAGIC
    str     r1, [r8]
    mov     r0, r8
    movs    r1, #192
    ldr     r2, =DRAW_CLEAN
    bl      ble_cache
    bl      boot_m4

    ldr     r0, =ble_ready
    movs    r1, #1
    str     r1, [r0]
    ldr     r0, =ble_address
    bl      ble_begin
    cmp     r0, #0
    ite     eq
    moveq   r0, #BLE_ERROR
    movne   r0, #BLE_ADVERTISING
    ldr     r1, =ble_state
    str     r0, [r1]
    bl      ble_publish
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
    ldr     r0, =ble_ready
    ldr     r0, [r0]
    cbz     r0, .Lsleep
    ldr     r4, =ble_state
    ldr     r0, [r4]
    cmp     r0, #BLE_ERROR
    beq     .Lsleep

    ldr     r5, =ble_message
    mov     r0, r5
    bl      ble_poll
    mov     r6, r0
    bl      ble_link
    cmp     r0, #0
    ite     eq
    moveq   r7, #BLE_ADVERTISING
    movne   r7, #BLE_CONNECTED
    cbz     r6, .Lstate_only

    @ Convert nonprintable input to '?' and clear trailing bytes.
    subs    r6, #1
    movs    r1, #0
.Lsanitize:
    cmp     r1, r6
    bhs     .Lzero_tail
    ldrb    r2, [r5, r1]
    cmp     r2, #32
    blo     .Lreplace
    cmp     r2, #126
    bls     .Lnext
.Lreplace:
    movs    r2, #63
    strb    r2, [r5, r1]
.Lnext:
    adds    r1, #1
    b       .Lsanitize
.Lzero_tail:
    movs    r2, #0
.Ltail:
    strb    r2, [r5, r1]
    adds    r1, #1
    cmp     r1, #24
    blo     .Ltail
    ldr     r8, =ble_count
    ldr     r0, [r8]
    adds    r0, #1
    str     r0, [r8]
    str     r7, [r4]
    bl      ble_publish
    cbz     r0, .Lsleep
    @ GATT ACK is updated only after M4 finished drawing.
    ldr     r0, [r8]
    bl      ble_ack
    b       .Lsleep

.Lstate_only:
    ldr     r0, [r4]
    cmp     r0, r7
    beq     .Lsleep
    str     r7, [r4]
    bl      ble_publish
.Lsleep:
    movs    r0, #10
    bl      delay
    pop     {r4-r8, pc}
.size loop, .-loop
.ltorg

@ Publish one stable snapshot; r0=1 after M4 ACK, 0 on timeout.
.section .text.ble_publish, "ax", %progbits
.global ble_publish
.type ble_publish, %function
.thumb_func
ble_publish:
    push    {r4-r8, lr}
    ldr     r4, =BLE_MAILBOX
    ldr     r0, =ble_state
    ldr     r1, [r0]
    str     r1, [r4, #BLE_STATE]
    ldr     r0, =ble_count
    ldr     r1, [r0]
    str     r1, [r4, #BLE_COUNT]
    ldr     r0, =ble_address
    add     r1, r4, #BLE_ADDRESS
    movs    r2, #5
.Laddress:
    ldr     r3, [r0], #4
    str     r3, [r1], #4
    subs    r2, #1
    bne     .Laddress
    ldr     r0, =ble_message
    add     r1, r4, #BLE_MESSAGE
    movs    r2, #6
.Lmessage:
    ldr     r3, [r0], #4
    str     r3, [r1], #4
    subs    r2, #1
    bne     .Lmessage
    add     r0, r4, #BLE_ADDRESS
    movs    r1, #64
    ldr     r2, =DRAW_CLEAN
    bl      ble_cache
    ldr     r5, [r4, #BLE_SEQ]
    adds    r5, #1
    it      eq
    moveq   r5, #1
    str     r5, [r4, #BLE_SEQ]
    add     r0, r4, #BLE_SEQ
    movs    r1, #32
    ldr     r2, =DRAW_CLEAN
    bl      ble_cache
    bl      millis
    mov     r6, r0
    movw    r7, #3000
.Lwait_ack:
    add     r0, r4, #BLE_ACK
    movs    r1, #32
    ldr     r2, =DRAW_INVALIDATE
    bl      ble_cache
    ldr     r0, [r4, #BLE_ACK]
    cmp     r0, r5
    beq     .Lpublished
    bl      millis
    subs    r0, r0, r6
    cmp     r0, r7
    blo     .Lwait_ack
    ldr     r0, =ble_ready
    movs    r1, #0
    str     r1, [r0]
    movs    r0, #0
    pop     {r4-r8, pc}
.Lpublished:
    movs    r0, #1
    pop     {r4-r8, pc}
.size ble_publish, .-ble_publish
.ltorg
@ r0=start, r1=bytes, r2=SCB cache operation.
.type ble_cache, %function
.thumb_func
ble_cache:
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
.size ble_cache, .-ble_cache
.ltorg

