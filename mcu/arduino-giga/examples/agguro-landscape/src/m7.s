@ ============================================================
@ SPDX-License-Identifier: Apache-2.0
@ GIGA R1: show a host-converted image on the LCD.
@ Arduino/Mbed initializes SDRAM and the display; assembly
@ copies RGB565 or expands an index into the active framebuffer.
@ ============================================================
.include "include/cortex.m7.inc"
.include "include/image.inc"

.if IMAGE_BPP != 1 && IMAGE_BPP != 2
    .error "Unsupported image pixel format"
.endif

.if ((IMAGE_VIEW_WIDTH == 800 && IMAGE_VIEW_HEIGHT == 480) || (IMAGE_VIEW_WIDTH == 480 && IMAGE_VIEW_HEIGHT == 800)) == 0
    .error "Unsupported display orientation"
.endif

.if IMAGE_WIDTH < 1 || IMAGE_WIDTH > IMAGE_VIEW_WIDTH || IMAGE_HEIGHT < 1 || IMAGE_HEIGHT > IMAGE_VIEW_HEIGHT
    .error "Image must fit the selected display orientation"
.endif

.section .bss.image, "aw", %nobits
.balign 8
display:
    .space 256

.section .rodata.image, "a", %progbits
.balign 4
image_palette:
    .if IMAGE_BPP == 1
    .incbin "assets/image.bin", 0, 512
    .endif
image_palette_end:
.if (image_palette_end - image_palette) != IMAGE_PALETTE_BYTES
    .error "Unexpected palette size"
.endif

.balign 4
image_pixels:
    .incbin "assets/image.bin", IMAGE_PALETTE_BYTES
image_end:
.if (image_end - image_pixels) != (IMAGE_WIDTH * IMAGE_HEIGHT * IMAGE_BPP)
    .error "Unexpected image asset size"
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

    @ Centre the image in native framebuffer coordinates.
    @ Swap dimensions only when the native and selected orientations differ.
    cmp     r6, #IMAGE_VIEW_WIDTH
    beq     .Lcentre_normal
    movw    r1, #IMAGE_HEIGHT     @ native image width
    movw    r2, #IMAGE_WIDTH      @ native image height
    b       .Lcentre
.Lcentre_normal:
    movw    r1, #IMAGE_WIDTH
    movw    r2, #IMAGE_HEIGHT
.Lcentre:
    sub     r0, r7, r2
    lsrs    r0, r0, #1
    mla     r8, r0, r5, r4
    sub     r0, r6, r1
    lsrs    r0, r0, #1
    add     r0, r8, r0, lsl #1
    mov     r1, r5
    mov     r2, r6
    bl      draw_image

    @ Publish all modified cache lines to memory for LTDC scanout.
    mov     r0, r4
    mul     r1, r5, r7
    bl      clean_framebuffer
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
    bx      lr
.size loop, .-loop

@ r0 = destination top-left, r1 = framebuffer pitch, r2 = native width.
@ Source pixels are row-major RGB565 or 8-bit palette indices.
@ Rotate only if native and selected orientations differ.
@ Landscape -> portrait: clockwise; portrait -> landscape: counterclockwise.
.section .text.draw_image, "ax", %progbits
.type draw_image, %function
.thumb_func
draw_image:
    push    {r4-r10, lr}
    mov     r4, r0                 @ destination row
    mov     r5, r1                 @ destination row stride
    .if IMAGE_BPP == 1
    ldr     r9, =image_palette
    .endif

    cmp     r2, #IMAGE_VIEW_WIDTH
    beq     .Lcopy_normal

    .if IMAGE_VIEW_WIDTH == 800
    @ Clockwise: start at bottom-left, walk up each source column.
    ldr     r6, =(image_pixels + (IMAGE_HEIGHT - 1) * IMAGE_WIDTH * IMAGE_BPP)
    movw    r7, #(IMAGE_WIDTH * IMAGE_BPP)
    rsbs    r7, r7, #0
    mov.w   r8, #IMAGE_BPP
    .else
    @ Counterclockwise: start at top-right, walk down each source column.
    ldr     r6, =(image_pixels + (IMAGE_WIDTH - 1) * IMAGE_BPP)
    movw    r7, #(IMAGE_WIDTH * IMAGE_BPP)
    mov.w   r8, #IMAGE_BPP
    rsb.w   r8, r8, #0
    .endif
    movw    r10, #IMAGE_HEIGHT    @ columns in rotated image
    movw    r2, #IMAGE_WIDTH      @ rows in rotated image
    b       .Lcopy_start

.Lcopy_normal:
    ldr     r6, =image_pixels
    movs    r7, #IMAGE_BPP
    movw    r8, #(IMAGE_WIDTH * IMAGE_BPP)
    movw    r10, #IMAGE_WIDTH
    movw    r2, #IMAGE_HEIGHT

.Lcopy_start:
.Lcopy_row:
    mov     r0, r6
    mov     r1, r4
    mov     r3, r10
.Lcopy_pixel:
    .if IMAGE_BPP == 1
    ldrb    r12, [r0]
    ldrh    r12, [r9, r12, lsl #1]
    .else
    ldrh    r12, [r0]
    .endif
    strh    r12, [r1], #2
    add     r0, r0, r7
    subs    r3, #1
    bne     .Lcopy_pixel
    add     r6, r6, r8
    add     r4, r4, r5
    subs    r2, #1
    bne     .Lcopy_row
    pop     {r4-r10, pc}
.size draw_image, .-draw_image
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
