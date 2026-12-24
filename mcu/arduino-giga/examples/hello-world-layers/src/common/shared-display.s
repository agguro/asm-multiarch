@ ============================================================
@ Cortex-M7 and Cortex-M4: independent copies of the same
@ read-only code. No RPC, no global data shared by the cores.
@ Landscape drawing on native LTDC RGB565 coordinates; fixed small 5x7 lab font.
@ ============================================================
.syntax unified
.thumb

@ Validate an already discovered RGB565 framebuffer.
@ Input/output: r0 base (zero on error), r1 pitch, r2 width, r3 height.
@ The caller supplies dimensions and the base from the Arduino driver.
@ No display-controller register access is necessary.
.section .text.shared_fb_validate, "ax", %progbits
.global shared_fb_validate
.type shared_fb_validate, %function
.thumb_func
shared_fb_validate:
    push    {r4-r8, lr}
    tst     r0, #1
    bne     .Lbad

    cmp     r2, #480
    bne     .Llandscape
    cmp     r3, #800
    bne     .Lbad
    b       .Lpitch
.Llandscape:
    cmp     r2, #800
    bne     .Lbad
    cmp     r3, #480
    bne     .Lbad
.Lpitch:
    lsls    r5, r2, #1
    cmp     r1, r5
    bne     .Lbad
    tst     r1, #1
    bne     .Lbad
    cmp     r1, #4096
    bhi     .Lbad

    mul     r5, r1, r3
    adds    r6, r0, r5
    bcs     .Lbad

    ldr     r4, =0x60000000        @ remapped external SDRAM
    ldr     r5, =0x60800000
    cmp     r0, r4
    blo     .Lbad
    cmp     r0, r5
    blo     .Lbounds
    ldr     r4, =0xc0000000        @ original SDRAM mapping
    ldr     r5, =0xc0800000
    cmp     r0, r4
    blo     .Lbad
    cmp     r0, r5
    bhs     .Lbad
.Lbounds:
    cmp     r6, r5
    bhi     .Lbad
    pop     {r4-r8, pc}
.Lbad:
    movs    r0, #0
    pop     {r4-r8, pc}
.size shared_fb_validate, .-shared_fb_validate
.ltorg

@ Clear visible pixels only: r0 base, r1 pitch, r2 width, r3 height.
.section .text.shared_fb_clear, "ax", %progbits
.global shared_fb_clear
.type shared_fb_clear, %function
.thumb_func
shared_fb_clear:
    push    {r4, r5, r6, lr}
    movs    r4, #0
.Lclear_row:
    mov     r5, r0
    mov     r6, r2
.Lclear_pixel:
    strh    r4, [r5], #2
    subs    r6, #1
    bne     .Lclear_pixel
    adds    r0, r0, r1
    subs    r3, #1
    bne     .Lclear_row
    pop     {r4, r5, r6, pc}
.size shared_fb_clear, .-shared_fb_clear

@ Draw only the two known lab messages (max 13 characters).
@ r0 framebuffer, r1 pitch, r2 ASCIIZ text, r3 y (48 or 96).
@ x = 32, scale 3, 5x7 font, white foreground, transparent background.
.section .text.shared_fb_text, "ax", %progbits
.global shared_fb_text
.type shared_fb_text, %function
.thumb_func
shared_fb_text:
    push    {r3-r11, lr}
    mov     r4, r2
    mov     r6, r1
    @ Rotate logical coordinates by 90 degrees:
    @ native_x = native_width - 1 - logical_y
    @ native_y = logical_x. Start at the low address of a 3x3 block.
    add     r5, r0, r6, lsl #5      @ logical x = 32
    add     r5, r5, r6              @ end of native scanline + 1
    sub     r5, r5, r3, lsl #1
    subs    r5, #6                  @ first 3-pixel block
    movw    r11, #0xffff
    movs    r3, #13                @ hard bound: width <= 234 pixels
.Lchar:
    cmp     r3, #0
    beq     .Ltext_done
    subs    r3, #1
    ldrb    r0, [r4], #1
    cmp     r0, #0
    beq     .Ltext_done
    ldr     r7, =font
.Lsearch:
    ldrb    r1, [r7]
    cmp     r1, #0
    beq     .Lnext
    cmp     r1, r0
    beq     .Lglyph
    adds    r7, #8
    b       .Lsearch
.Lglyph:
    adds    r7, #1
    mov.w   r8, #7
    mov     r9, r5
.Lglyph_row:
    ldrb    r0, [r7], #1
    movs    r1, #16
    mov     r10, r9
.Lglyph_col:
    tst     r0, r1
    beq     .Lskip_pixel
    @ Three by three RGB565 block, each row separated by pitch.
    strh    r11, [r10, #0]
    strh    r11, [r10, #2]
    strh    r11, [r10, #4]
    add     r12, r10, r6
    strh    r11, [r12, #0]
    strh    r11, [r12, #2]
    strh    r11, [r12, #4]
    add     r12, r12, r6
    strh    r11, [r12, #0]
    strh    r11, [r12, #2]
    strh    r11, [r12, #4]
.Lskip_pixel:
    add     r10, r10, r6, lsl #1
    add     r10, r10, r6
    lsrs    r1, #1
    bne     .Lglyph_col
    sub     r9, r9, #6
    subs.w  r8, r8, #1
    bne     .Lglyph_row
.Lnext:
    add     r5, r5, r6, lsl #4     @ six cells x three pixels
    add     r5, r5, r6, lsl #1
    b       .Lchar
.Ltext_done:
    pop     {r3-r11, pc}
.size shared_fb_text, .-shared_fb_text
.ltorg

@ Original small bitmap glyphs (ASCII, then seven 5-bit rows).
.section .rodata.shared_font, "a", %progbits
.balign 4
font:
    .byte 'h',16,16,22,25,17,17,17
    .byte 'e',0,0,14,17,31,16,14
    .byte 'l',12,4,4,4,4,4,14
    .byte 'o',0,0,14,17,17,17,14
    .byte ' ',0,0,0,0,0,0,0
    .byte 'f',6,9,8,28,8,8,8
    .byte 'r',0,0,22,25,16,16,16
    .byte 'm',0,0,26,21,21,21,21
    .byte '7',31,1,2,4,8,8,8
    .byte '4',2,6,10,18,31,2,2
    .byte 0,0,0,0,0,0,0,0
