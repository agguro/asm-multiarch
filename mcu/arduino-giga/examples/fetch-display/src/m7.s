@ ============================================================
@ SPDX-License-Identifier: Apache-2.0
@ GIGA R1: show the owner's logo in the centre of the LCD.
@ Arduino/Mbed initializes SDRAM and the display; the image
@ itself is rendered in assembly directly into active RGB565.
@ ============================================================
.include "include/cortex.m7.inc"

.equ LOGO_WIDTH,  400
.equ LOGO_HEIGHT, 400
.equ LOGO_PITCH,  800

.section .bss.logo, "aw", %nobits
.balign 8
display:
    .space 256

.section .rodata.logo, "a", %progbits
.balign 4
logo_pixels:
    .incbin "assets/logo.rgb565"
logo_end:
.if (logo_end - logo_pixels) != (LOGO_WIDTH * LOGO_HEIGHT * 2)
    .error "Unexpected logo asset size"
.endif

.section .rodata.error, "a", %progbits
invalid_message:
    .asciz "FB invalid"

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

    @ Centre the 400x400 image in native framebuffer coordinates.
    @ dest = fb + ((height - 400)/2)*pitch + (width - 400)
    sub     r0, r7, #LOGO_HEIGHT
    lsrs    r0, r0, #1
    mla     r8, r0, r5, r4
    sub     r0, r6, #LOGO_WIDTH
    add     r0, r8, r0
    mov     r1, r5
    mov     r2, r6
    bl      draw_logo

    @ Publish all modified cache lines to memory for LTDC scanout.
    mov     r0, r4
    mul     r1, r5, r7
    bl      clean_framebuffer
.ifdef LOGO_CAPTURE
    @ Publish the static image only after all cache lines are clean.
    mov     r0, r4
    mov     r1, r6
    mov     r2, r7
    bl      capture_init
.endif
    pop     {r4-r8, pc}

.Linvalid:
    @ Error path only: the existing Arduino display text method.
    ldr     r4, =display
    mov     r0, r4
    movs    r1, #0
    bl      _ZN15GigaDisplay_GFX10fillScreenEt
    mov     r0, r4
    movs    r1, #2
    bl      _ZN12Adafruit_GFX11setTextSizeEh
    mov     r0, r4
    ldr     r1, =invalid_message
    bl      _ZN7arduino5Print5printEPKc
    pop     {r4-r8, pc}
.size setup, .-setup
.ltorg

.section .text.loop, "ax", %progbits
.global loop
.type loop, %function
.thumb_func
loop:
.ifdef LOGO_CAPTURE
    b       capture_poll
.else
    bx      lr
.endif
.size loop, .-loop

@ r0 = destination top-left, r1 = framebuffer pitch, r2 = native width.
@ Source pixels are ordinary row-major 400 x 400 RGB565.
@ Native portrait display: rotate clockwise for landscape viewing.
@ Native landscape display: copy without rotation.
.section .text.draw_logo, "ax", %progbits
.type draw_logo, %function
.thumb_func
draw_logo:
    push    {r4-r8, lr}
    mov     r4, r0                 @ destination row
    mov     r5, r1                 @ destination row stride

    cmp     r2, #480
    bne     .Lcopy_normal
    ldr     r6, =(logo_pixels + (LOGO_HEIGHT - 1) * LOGO_PITCH)
    movw    r7, #LOGO_PITCH
    rsbs    r7, r7, #0             @ source pixel step = -800
    mov.w   r8, #2                 @ next source row base = +2
    b       .Lcopy_start

.Lcopy_normal:
    ldr     r6, =logo_pixels
    movs    r7, #2
    movw    r8, #LOGO_PITCH

.Lcopy_start:
    movw    r2, #LOGO_HEIGHT
.Lcopy_row:
    mov     r0, r6
    mov     r1, r4
    movw    r3, #LOGO_WIDTH
.Lcopy_pixel:
    ldrh    r12, [r0]
    strh    r12, [r1], #2
    add     r0, r0, r7
    subs    r3, #1
    bne     .Lcopy_pixel
    add     r6, r6, r8
    add     r4, r4, r5
    subs    r2, #1
    bne     .Lcopy_row
    pop     {r4-r8, pc}
.size draw_logo, .-draw_logo
.ltorg

@ r0 = first address, r1 = byte count. Cortex-M7 only.
.section .text.clean_framebuffer, "ax", %progbits
.type clean_framebuffer, %function
.thumb_func
clean_framebuffer:
    dsb     sy
    ldr     r2, =0xe000ed14         @ SCB CCR
    ldr     r3, [r2]
    tst     r3, #0x10000            @ D-cache enabled?
    beq     .Lclean_done
    add     r1, r0, r1
    adds    r1, #31
    bic     r1, r1, #31
    bic     r0, r0, #31
    ldr     r2, =0xe000ef68         @ DCCMVAC
.Lclean:
    cmp     r0, r1
    bhs     .Lclean_done
    str     r0, [r2]
    adds    r0, #32
    b       .Lclean
.Lclean_done:
    dsb     sy
    isb
    bx      lr
.size clean_framebuffer, .-clean_framebuffer
.ltorg
