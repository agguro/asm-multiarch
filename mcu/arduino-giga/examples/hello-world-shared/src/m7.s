@ ============================================================
@ Cortex-M7: initialize display, draw directly, start Cortex-M4
@ ============================================================
.include "include/cortex.m7.inc"
.include "include/stm32h747.inc"
.include "include/shared-framebuffer.inc"

.section .bss.shared_m7, "aw", %nobits
.balign 8
display:
    .space 256

.section .rodata.shared_m7, "a", %progbits
message:
    .asciz "hello from m7"
.section .data.shared_m7, "aw", %progbits
invalid:
    .ascii "FB invalid\naddr="
invalid_addr:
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

    @ Clear once, then draw M7 in its own region.
    bl      shared_fb_clear
    mov     r0, r4
    mov     r1, r5
    ldr     r2, =message
    movs    r3, #48                 @ first line, native coordinates
    bl      shared_fb_text

    @ Publish all dirty cache lines before M4 can touch the buffer.
    mov     r0, r4
    mul     r1, r5, r7
    bl      clean_framebuffer

    @ Enable D2 SRAM before publishing the descriptor.
    ldr     r0, =RCC_AHB2ENR
    ldr     r1, [r0]
    orr     r1, r1, #RCC_D2_SRAM_ENABLE
    str     r1, [r0]
    ldr     r1, [r0]
    dsb     sy

    @ The descriptor describes the already active buffer, not a command.
    ldr     r0, =SHARED_FB_MAILBOX
    movs    r1, #0
    str     r1, [r0, #SHARED_FB_MAGIC_OFFSET]
    str     r4, [r0, #SHARED_FB_ADDR_OFFSET]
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

    @ No more framebuffer writes by M7 after starting M4.
    pop     {r4-r8, pc}

.Linvalid:
    @ Diagnostic only: show the actual driver values, in hexadecimal.
    mov     r0, r4
    ldr     r1, =invalid_addr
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
