@ =============================================================================
@ Wi-Fi M7: display handover and station status producer.
@ =============================================================================
.include "include/cortex.m7.inc"
.include "include/stm32h747.inc"
.include "include/draw.inc"
.include "include/wifi.inc"

.section .bss.wifi, "aw", %nobits
.balign 8
display:      .space 256
wifi_ready:  .space 4
attempts:    .space 4
next_retry:  .space 4
sample:      .space 12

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
    bl      wifi_cache

    ldr     r0, =WIFI_RCC_AHB4LPENR
    ldr     r1, [r0]
    orr     r1, r1, #WIFI_SRAM4LPEN
    str     r1, [r0]
    ldr     r1, [r0]
    dsb     sy

    ldr     r8, =WIFI_MAILBOX
    mov     r0, r8
    movs    r1, #48
    movs    r2, #0
.Lzero_mailbox:
    str     r2, [r0], #4
    subs    r1, #1
    bne     .Lzero_mailbox
    str     r4, [r8, #WIFI_FB]
    str     r6, [r8, #WIFI_WIDTH]
    str     r7, [r8, #WIFI_HEIGHT]
    @ Immutable local SSID (never pass the password to M4).
    bl      wifi_ssid
    add     r1, r8, #WIFI_SSID
    movs    r2, #32
.Lssid:
    ldrb    r3, [r0], #1
    cbz     r3, .Lssid_done
    cmp     r3, #32
    blo     .Lssid_replace
    cmp     r3, #126
    bls     .Lssid_store
.Lssid_replace:
    movs    r3, #63
.Lssid_store:
    strb    r3, [r1], #1
    subs    r2, #1
    bne     .Lssid
.Lssid_done:
    ldr     r1, =WIFI_MAGIC
    str     r1, [r8]
    mov     r0, r8
    movs    r1, #192
    ldr     r2, =DRAW_CLEAN
    bl      wifi_cache
    bl      boot_m4
    ldr     r0, =wifi_ready
    movs    r1, #1
    str     r1, [r0]
    bl      wifi_init
.Linvalid:
    pop     {r4-r8, pc}
.size setup, .-setup
.ltorg

@ Arduino loop: sample once per second; retry at most every 15 seconds
@ after the previous connection attempt returned. Millis wrap is safe.
.section .text.loop, "ax", %progbits
.global loop
.type loop, %function
.thumb_func
loop:
    push    {r4-r8, lr}
    ldr     r0, =wifi_ready
    ldr     r0, [r0]
    cbz     r0, .Lsleep
    ldr     r4, =sample
    ldr     r5, =attempts
    ldr     r6, =next_retry
    ldr     r0, [r5]
    cbz     r0, .Lconnect          @ first attempt before sampling
    mov     r0, r4
    bl      wifi_sample
    mov     r7, r0
    cmp     r7, #1
    beq     .Lconnected
    bl      millis
    ldr     r1, [r6]
    subs    r0, r0, r1
    bpl     .Lconnect
    b       .Lnot_connected
.Lconnect:
    ldr     r0, [r5]
    adds    r0, #1
    str     r0, [r5]
    movs    r0, #0
    str     r0, [r4, #SAMPLE_IP]
    str     r0, [r4, #SAMPLE_RSSI]
    str     r0, [r4, #SAMPLE_RAW]
    movs    r0, #WIFI_CONNECTING
    bl      wifi_publish           @ status visible during blocking begin()
    ldr     r0, =wifi_ready
    ldr     r0, [r0]
    cbz     r0, .Lsleep
    bl      wifi_begin
    bl      millis
    movw    r1, #WIFI_RETRY_MS
    adds    r0, r0, r1
    str     r0, [r6]
    mov     r0, r4
    bl      wifi_sample
    mov     r7, r0
    cmp     r7, #1
    bne     .Lnot_connected
.Lconnected:
    bl      millis
    movw    r1, #WIFI_RETRY_MS
    adds    r0, r0, r1
    str     r0, [r6]
    movs    r0, #WIFI_CONNECTED
    b       .Lpublish
.Lnot_connected:
    cmp     r7, #2
    ite     eq
    moveq   r0, #WIFI_DHCP
    movne   r0, #WIFI_RETRY
.Lpublish:
    bl      wifi_publish
.Lsleep:
    movw    r0, #WIFI_POLL_MS
    bl      delay
    pop     {r4-r8, pc}
.size loop, .-loop
.ltorg

@ r0=normalized status. Publish only changed fields. Acknowledge before
@ reusing the request line; disable relay on a failed ACK rather than race.
.global wifi_publish
.type wifi_publish, %function
.thumb_func
wifi_publish:
    push    {r4-r8, lr}
    ldr     r4, =WIFI_MAILBOX
    ldr     r5, =sample
    ldr     r6, =attempts
    ldr     r1, [r4, #WIFI_STATE]
    cmp     r0, r1
    bne     .Lchanged
    ldr     r1, [r5, #SAMPLE_IP]
    ldr     r2, [r4, #WIFI_IP]
    cmp     r1, r2
    bne     .Lchanged
    ldr     r1, [r5, #SAMPLE_RSSI]
    ldr     r2, [r4, #WIFI_RSSI]
    cmp     r1, r2
    bne     .Lchanged
    ldr     r1, [r6]
    ldr     r2, [r4, #WIFI_ATTEMPTS]
    cmp     r1, r2
    bne     .Lchanged
    ldr     r1, [r5, #SAMPLE_RAW]
    ldr     r2, [r4, #WIFI_RAW]
    cmp     r1, r2
    beq     .Lpublish_done
.Lchanged:
    str     r0, [r4, #WIFI_STATE]
    ldr     r1, [r5, #SAMPLE_IP]
    str     r1, [r4, #WIFI_IP]
    ldr     r1, [r5, #SAMPLE_RSSI]
    str     r1, [r4, #WIFI_RSSI]
    ldr     r1, [r6]
    str     r1, [r4, #WIFI_ATTEMPTS]
    ldr     r1, [r5, #SAMPLE_RAW]
    str     r1, [r4, #WIFI_RAW]
    ldr     r5, [r4, #WIFI_SEQ]
    adds    r5, #1
    it      eq
    moveq   r5, #1
    str     r5, [r4, #WIFI_SEQ]
    add     r0, r4, #WIFI_SEQ
    movs    r1, #32
    ldr     r2, =DRAW_CLEAN
    bl      wifi_cache
    bl      millis
    mov     r6, r0
    movw    r7, #3000
.Lwait_ack:
    add     r0, r4, #WIFI_ACK
    movs    r1, #32
    ldr     r2, =DRAW_INVALIDATE
    bl      wifi_cache
    ldr     r0, [r4, #WIFI_ACK]
    cmp     r0, r5
    beq     .Lpublish_done
    bl      millis
    subs    r0, r0, r6
    cmp     r0, r7
    blo     .Lwait_ack
    ldr     r0, =wifi_ready
    movs    r1, #0
    str     r1, [r0]
.Lpublish_done:
    pop     {r4-r8, pc}
.size wifi_publish, .-wifi_publish
.ltorg
@ r0=start, r1=bytes, r2=SCB cache operation.
.type wifi_cache, %function
.thumb_func
wifi_cache:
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
.size wifi_cache, .-wifi_cache
.ltorg

