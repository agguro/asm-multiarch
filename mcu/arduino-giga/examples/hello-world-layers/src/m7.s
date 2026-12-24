@ ============================================================
@ Cortex-M7: initialize both LTDC layers, draw to layer 1, start M4
@ ============================================================
.include "include/cortex.m7.inc"
.include "include/stm32h747.inc"
.include "include/shared-framebuffer.inc"
.include "include/ltdc-layers.inc"

.section .bss.shared_m7, "aw", %nobits
.balign 8
display:
    .space 256

.section .rodata.shared_m7, "a", %progbits
message:
    .asciz "hello from m7"
.section .data.shared_m7, "aw", %progbits
invalid:
    .ascii "Layers invalid\nL1="
invalid_addr:
    .ascii "00000000\nL2="
invalid_upper:
    .ascii "00000000\nw="
invalid_width:
    .ascii "00000000\nh="
invalid_height:
    .asciz "00000000"

.section .text.setup, "ax", %progbits
.global setup
.type setup, %function
.thumb_func
setup:
    push    {r4-r8, lr}

    @ Existing, tested library: only initialize the hardware.
    @ Do not use GFX drawing functions on the success path.
    ldr     r0, =display
    bl      _ZN15GigaDisplay_GFXC1Ev
    ldr     r0, =display
    bl      _ZN15GigaDisplay_GFX5beginEv

    @ Query the actual installed Arduino_H7_Video driver.
    @ Its RGB565 framebuffers are tightly packed (2 bytes/pixel).
    bl      _Z24dsi_getActiveFrameBufferv
    mov     r4, r0
    bl      _Z25dsi_getCurrentFrameBufferv
    mov     r8, r0

    @ The driver initialized layer 1 at the lower address and
    @ layer 2 at the next address. Active/pending may be reversed.
    cmp     r4, r8
    bls     .Lsorted
    mov     r0, r4
    mov     r4, r8
    mov     r8, r0
.Lsorted:
    bl      _Z19dsi_getDisplayXSizev
    mov     r6, r0
    bl      _Z19dsi_getDisplayYSizev
    mov     r7, r0
    lsls    r5, r6, #1

    mov     r0, r4
    mov     r1, r5
    mov     r2, r6
    mov     r3, r7
    bl      shared_fb_validate
    cmp     r0, #0
    beq     .Linvalid

    mov     r0, r8
    mov     r1, r5
    mov     r2, r6
    mov     r3, r7
    bl      shared_fb_validate
    cmp     r0, #0
    beq     .Linvalid

    @ Ensure two distinct, contiguous, non-overlapping buffers.
    mla     r0, r5, r7, r4
    cmp     r8, r0
    bne     .Linvalid

    @ Initialize both buffers to black before ownership is split.
    mov     r0, r4
    mov     r1, r5
    mov     r2, r6
    mov     r3, r7
    bl      shared_fb_clear
    mov     r0, r8
    mov     r1, r5
    mov     r2, r6
    mov     r3, r7
    bl      shared_fb_clear
    mov     r0, r4
    mov     r1, r5
    ldr     r2, =message
    movs    r3, #48                 @ first line, landscape coordinates
    bl      shared_fb_text

    @ Publish all dirty cache lines before M4 can touch the buffer.
    mov     r0, r4
    mul     r1, r5, r7
    lsls    r1, #1
    bl      clean_framebuffer

    @ Replace the Arduino ping-pong configuration with two
    @ simultaneous full-screen layers. Layer 2: black is transparent.
    bl      enable_layers

    @ Enable D2 SRAM before publishing the descriptor.
    ldr     r0, =RCC_AHB2ENR
    ldr     r1, [r0]
    orr     r1, r1, #RCC_D2_SRAM_ENABLE
    str     r1, [r0]
    ldr     r1, [r0]
    dsb     sy

    @ Give M4 ownership of layer 2 only.
    ldr     r0, =SHARED_FB_MAILBOX
    movs    r1, #0
    str     r1, [r0, #SHARED_FB_MAGIC_OFFSET]
    str     r8, [r0, #SHARED_FB_ADDR_OFFSET]
    str     r5, [r0, #SHARED_FB_PITCH_OFFSET]
    str     r6, [r0, #SHARED_FB_WIDTH_OFFSET]
    str     r7, [r0, #SHARED_FB_HEIGHT_OFFSET]
    dmb     sy
    ldr     r1, =SHARED_FB_MAGIC
    str     r1, [r0, #SHARED_FB_MAGIC_OFFSET]
    movs    r1, #SHARED_FB_SIZE
    bl      clean_framebuffer

    @ Now M4 can safely read the descriptor and draw its own pixels.
    bl      boot_m4

    @ No display swaps or drawing to layer 2 after starting M4.
    pop     {r4-r8, pc}

.Linvalid:
    @ Diagnostic only: show the actual driver values, in hexadecimal.
    mov     r0, r4
    ldr     r1, =invalid_addr
    bl      hex8
    mov     r0, r8
    ldr     r1, =invalid_upper
    bl      hex8
    mov     r0, r6
    ldr     r1, =invalid_width
    bl      hex8
    mov     r0, r7
    ldr     r1, =invalid_height
    bl      hex8

    ldr     r4, =display
    mov     r0, r4
    movs    r1, #0
    bl      _ZN15GigaDisplay_GFX10fillScreenEt
    mov     r0, r4
    movs    r1, #2
    bl      _ZN12Adafruit_GFX11setTextSizeEh
    mov     r0, r4
    ldr     r1, =invalid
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

@ Both layers retain the geometry, format, alpha and blending
@ already configured by Arduino_H7_Video. Only layer enable,
@ color key and shadow reload are changed.
.section .text.enable_layers, "ax", %progbits
.type enable_layers, %function
.thumb_func
enable_layers:
    ldr     r0, =LTDC_L2_CKCR
    movs    r1, #0                 @ RGB888 black color key
    str     r1, [r0]

    ldr     r0, =LTDC_L1_CR
    ldr     r1, [r0]
    bic     r1, r1, #LTDC_COLKEN
    orr     r1, r1, #LTDC_LEN
    str     r1, [r0]

    ldr     r0, =LTDC_L2_CR
    ldr     r1, [r0]
    orr     r1, r1, #(LTDC_LEN | LTDC_COLKEN)
    str     r1, [r0]
    dsb     sy

    ldr     r0, =LTDC_SRCR
    movs    r1, #LTDC_SRCR_IMR
    str     r1, [r0]
    dsb     sy
    bx      lr
.size enable_layers, .-enable_layers
.ltorg

@ r0 = first address, r1 = byte count. M7 only.
@ Clean cache by address, 32-byte Cortex-M7 cache lines.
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


@ Write eight hexadecimal digits, r0 value, r1 destination.
.section .text.hex8, "ax", %progbits
.type hex8, %function
.thumb_func
hex8:
    movs    r2, #8
.Lhex:
    lsrs    r3, r0, #28
    cmp     r3, #10
    blo     .Ldigit
    adds    r3, #55
    b       .Lstore
.Ldigit:
    adds    r3, #48
.Lstore:
    strb    r3, [r1], #1
    lsls    r0, #4
    subs    r2, #1
    bne     .Lhex
    bx      lr
.size hex8, .-hex8
