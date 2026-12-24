@ ============================================================
@ SPDX-License-Identifier: Apache-2.0
@ Cortex-M4: ASCII command parser and RGB565 rasterizer.
@ M4 owns framebuffer contents; LTDC scans them concurrently.
@ ============================================================
.include "include/cortex.m4.inc"
.include "include/draw.inc"

.section .text.main, "ax", %progbits
.global main
.type main, %function
.thumb_func
main:
    ldr     r4, =DRAW_MAILBOX
    ldr     r0, [r4]
    ldr     r1, =DRAW_MAGIC
    cmp     r0, r1
    bne     .Lidle
    dmb     sy
    ldr     r5, [r4, #DRAW_FB]
    ldr     r0, [r4, #DRAW_WIDTH]
    ldr     r1, [r4, #DRAW_HEIGHT]
    cmp     r0, #480
    bne     .Llandscape
    cmp     r1, #800
    bne     .Lidle
    b       .Lgeometry_ok
.Llandscape:
    cmp     r0, #800
    bne     .Lidle
    cmp     r1, #480
    bne     .Lidle
.Lgeometry_ok:
    tst     r5, #3
    bne     .Lidle
    ldr     r0, =DRAW_FRAME
    adds    r2, r5, r0
    bcs     .Lidle
    ldr     r0, =0x60000000
    ldr     r1, =0x60800000
    cmp     r5, r0
    blo     .Lidle
    cmp     r5, r1
    blo     .Lend
    ldr     r0, =0xc0000000
    ldr     r1, =0xc0800000
    cmp     r5, r0
    blo     .Lidle
    cmp     r5, r1
    bhs     .Lidle
.Lend:
    cmp     r2, r1
    bhi     .Lidle
    movs    r6, #0
.Lwait:
    ldr     r7, [r4, #DRAW_REQUEST]
    cmp     r7, r6
    beq     .Lwait
    dmb     sy
    ldr     r1, [r4, #DRAW_LENGTH]
    cmp     r1, #1
    blo     .Lbad
    cmp     r1, #DRAW_MAX
    bhs     .Lbad
    add     r0, r4, #DRAW_COMMAND
    ldrb    r2, [r0, r1]
    cmp     r2, #0
    bne     .Lbad
    bl      draw_command
    b       .Lpublish
.Lbad:
    movs    r0, #1
.Lpublish:
    dsb     sy                      @ all pixel writes complete before ACK
    str     r0, [r4, #DRAW_STATUS]
    dmb     sy
    str     r7, [r4, #DRAW_RESPONSE]
    dsb     sy
    mov     r6, r7
    b       .Lwait
.Lidle:
    wfi
    b       .Lidle
.size main, .-main
.ltorg

@ r0=input, r1=literal; return next input byte or zero.
.type draw_match, %function
.thumb_func
draw_match:
.Lmatch:
    ldrb    r2, [r1], #1
    cbz     r2, .Lmatched
    ldrb    r3, [r0], #1
    cmp     r2, r3
    beq     .Lmatch
    movs    r0, #0
.Lmatched:
    bx      lr
.size draw_match, .-draw_match

@ r0=input, r1=inclusive maximum, r2=delimiter.
@ Return r0=next byte (zero on error), r1=number.
.type draw_number, %function
.thumb_func
draw_number:
    push    {r4-r6, lr}
    movs    r3, #0
    movs    r4, #0
.Lnumber:
    ldrb    r5, [r0], #1
    cmp     r5, r2
    beq     .Lnumber_end
    subs    r5, #48
    cmp     r5, #9
    bhi     .Lnumber_bad
    movs    r6, #10
    mla     r3, r3, r6, r5
    cmp     r3, r1
    bhi     .Lnumber_bad
    movs    r4, #1
    b       .Lnumber
.Lnumber_end:
    cbz     r4, .Lnumber_bad
    mov     r1, r3
    pop     {r4-r6, pc}
.Lnumber_bad:
    movs    r0, #0
    pop     {r4-r6, pc}
.size draw_number, .-draw_number

@ r0=NUL-terminated command. Return zero on success.
@ Table entries: prefix address, parameter schema, handler.
@ x/y = coordinate; r = radius; s = side; z = scale; t = text.
@ Validate the ENTIRE command before drawing any pixels.
.global draw_command
.type draw_command, %function
.thumb_func
draw_command:
    push    {r4-r8, lr}
    mov     r4, r0
    ldr     r1, =clear_text
    bl      draw_match
    cmp     r0, #0
    beq     .Ltry_command
    ldrb    r1, [r0]
    cmp     r1, #0
    bne     .Lcommand_bad
    bl      draw_clear
    b       .Lcommand_ok
.Ltry_command:
    ldr     r8, =commands
.Lcommand_match:
    ldr     r1, [r8]
    cmp     r1, #0
    beq     .Lcommand_bad
    mov     r0, r4
    bl      draw_match
    cmp     r0, #0
    bne     .Lcommand_found
    add     r8, r8, #12
    b       .Lcommand_match
.Lcommand_found:
    mov     r4, r0
    ldr     r5, =colors
.Lcolor:
    ldr     r1, [r5]
    cmp     r1, #0
    beq     .Lcommand_bad
    mov     r0, r4
    bl      draw_match
    cbnz    r0, .Lcolor_ok
    adds    r5, #8
    b       .Lcolor
.Lcolor_ok:
    ldr     r1, [r5, #4]
    ldr     r6, =draw_color
    str     r1, [r6]
    ldr     r6, =draw_points
    ldr     r7, [r8, #4]
.Lparam:
    ldrb    r4, [r7], #1
    cmp     r4, #0
    beq     .Ldispatch
    cmp     r4, #'t'
    beq     .Ltext_param
    movw    r1, #800
    cmp     r4, #'y'
    it      eq
    moveq.w r1, #480
    cmp     r4, #'z'
    it      eq
    moveq   r1, #16
    ldrb    r2, [r7]
    cmp     r2, #0
    ite     eq
    moveq   r2, #0
    movne   r2, #44
    bl      draw_number
    cmp     r0, #0
    beq     .Lcommand_bad
    cmp     r4, #'x'
    bne     .Lparam_y
    cmp     r1, #800
    it      eq
    subeq   r1, #1
    b       .Lparam_store
.Lparam_y:
    cmp     r4, #'y'
    bne     .Lparam_size
    cmp     r1, #480
    it      eq
    subeq   r1, #1
    b       .Lparam_store
.Lparam_size:
    cmp     r4, #'r'
    beq     .Lparam_store
    cmp     r1, #0
    beq     .Lcommand_bad
.Lparam_store:
    str     r1, [r6], #4
    b       .Lparam
.Ltext_param:
    @ Text is the final parameter; spaces and commas are literal.
    str     r0, [r6]
    ldrb    r1, [r0]
    cbz     r1, .Lcommand_bad
.Ltext_validate:
    ldrb    r1, [r0], #1
    cbz     r1, .Ldispatch
    cmp     r1, #32
    blo     .Lcommand_bad
    cmp     r1, #126
    bhi     .Lcommand_bad
    b       .Ltext_validate
.Ldispatch:
    ldr     r0, [r8, #8]
    blx     r0
.Lcommand_ok:
    movs    r0, #0
    pop     {r4-r8, pc}
.Lcommand_bad:
    movs    r0, #1
    pop     {r4-r8, pc}
.size draw_command, .-draw_command
.ltorg

.global draw_cmd_line
.type draw_cmd_line, %function
.thumb_func
draw_cmd_line:
    ldr     r12, =draw_points
    ldm     r12, {r0-r3}
    b       draw_line
.size draw_cmd_line, .-draw_cmd_line
.ltorg

@ Black RGB565, two pixels per aligned word.
.type draw_clear, %function
.thumb_func
draw_clear:
    ldr     r0, =DRAW_MAILBOX
    ldr     r0, [r0, #DRAW_FB]
    ldr     r1, =DRAW_FRAME
    add     r1, r1, r0
    movs    r2, #0
.Lclear:
    str     r2, [r0], #4
    cmp     r0, r1
    blo     .Lclear
    bx      lr
.size draw_clear, .-draw_clear
.ltorg

@ r0=x, r1=y, r2=RGB565. Clip signed coordinates before memory access.
@ Use word reads AND writes in SDRAM, preserving the adjacent pixel.
.global draw_pixel
.type draw_pixel, %function
.thumb_func
draw_pixel:
    cmp     r0, #800
    bhs     .Lpixel_skip
    cmp     r1, #480
    bhs     .Lpixel_skip
    push    {r4-r6, lr}
    ldr     r3, =DRAW_MAILBOX
    ldr     r4, [r3, #DRAW_FB]
    ldr     r5, [r3, #DRAW_WIDTH]
    cmp     r5, #480
    bne     .Lpixel_landscape
    movw    r3, #479
    subs    r1, r3, r1
    mla     r0, r0, r5, r1
    b       .Lpixel_addr
.Lpixel_landscape:
    mla     r0, r1, r5, r0
.Lpixel_addr:
    add     r4, r4, r0, lsl #1
    bic     r5, r4, #3
    ldr     r6, [r5]
    tst     r4, #2
    ite     eq
    bfieq   r6, r2, #0, #16
    bfine   r6, r2, #16, #16
    str     r6, [r5]
    pop     {r4-r6, pc}
.Lpixel_skip:
    bx      lr
.size draw_pixel, .-draw_pixel
.ltorg

@ Integer Bresenham. Canonicalize endpoint order for identical pixels
@ when swapping the endpoints (including slopes with exact ties).
.global draw_line
.type draw_line, %function
.thumb_func
draw_line:
    push    {r4-r11, r12, lr}
    sub     sp, #8
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2
    mov     r7, r3
    cmp     r4, r6
    bhi     .Lswap
    blo     .Lsorted
    cmp     r5, r7
    bls     .Lsorted
.Lswap:
    mov     r0, r4
    mov     r4, r6
    mov     r6, r0
    mov     r0, r5
    mov     r5, r7
    mov     r7, r0
.Lsorted:
    sub     r8, r6, r4              @ dx >= 0
    subs    r9, r7, r5
    bmi     .Lnegative_y
    rsb     r9, r9, #0
    mov.w   r11, #1
    b       .Lline_start
.Lnegative_y:
    mvn     r11, #0
.Lline_start:
    add     r0, r8, r9              @ dx - abs(dy)
    str     r0, [sp]
    ldr     r0, =draw_color
    ldr     r10, [r0]
.Lplot:
    mov     r0, r4
    mov     r1, r5
    mov     r2, r10
    bl      draw_pixel
    cmp     r4, r6
    bne     .Lstep
    cmp     r5, r7
    beq     .Lline_done
.Lstep:
    ldr     r0, [sp]
    lsls    r1, r0, #1
    cmp     r1, r9
    blt     .Lskip_x
    add     r0, r0, r9
    adds    r4, #1
.Lskip_x:
    cmp     r1, r8
    bgt     .Lskip_y
    add     r0, r0, r8
    add     r5, r5, r11
.Lskip_y:
    str     r0, [sp]
    b       .Lplot
.Lline_done:
    add     sp, #8
    pop     {r4-r11, r12, pc}
.size draw_line, .-draw_line
.ltorg

.section .rodata.draw, "a", %progbits
.balign 4
colors:
    .word red,     0xf800
    .word green,   0x07e0
    .word blue,    0x001f
    .word white,   0xffff
    .word black,   0x0000
    .word yellow,  0xffe0
    .word cyan,    0x07ff
    .word magenta, 0xf81f
    .word 0, 0
red:        .asciz "red,"
green:      .asciz "green,"
blue:       .asciz "blue,"
white:      .asciz "white,"
black:      .asciz "black,"
yellow:     .asciz "yellow,"
cyan:       .asciz "cyan,"
magenta:    .asciz "magenta,"
clear_text: .asciz "clear"
.balign 4
commands:
    .word line_text,       args_xyxy,   draw_cmd_line
    .word pixel_text,      args_xy,     draw_cmd_pixel
    .word rect_text,       args_xyxy,   draw_cmd_rect
    .word fillrect_text,   args_xyxy,   draw_cmd_fillrect
    .word square_text,     args_xys,    draw_cmd_square
    .word fillsquare_text, args_xys,    draw_cmd_fillsquare
    .word circle_text,     args_xyr,    draw_cmd_circle
    .word fillcircle_text, args_xyr,    draw_cmd_fillcircle
    .word triangle_text,   args_xyxyxy, draw_cmd_triangle
    .word filltri_text,    args_xyxyxy, draw_cmd_filltriangle
    .word text_text,       args_xyzt,   draw_cmd_text
    .word 0, 0, 0
line_text:       .asciz "line "
pixel_text:      .asciz "pixel "
rect_text:       .asciz "rect "
fillrect_text:   .asciz "fillrect "
square_text:     .asciz "square "
fillsquare_text: .asciz "fillsquare "
circle_text:     .asciz "circle "
fillcircle_text: .asciz "fillcircle "
triangle_text:   .asciz "triangle "
filltri_text:    .asciz "filltriangle "
text_text:       .asciz "text "
args_xy:         .asciz "xy"
args_xyxy:       .asciz "xyxy"
args_xys:        .asciz "xys"
args_xyr:        .asciz "xyr"
args_xyxyxy:     .asciz "xyxyxy"
args_xyzt:       .asciz "xyzt"

.section .bss.draw, "aw", %nobits
.balign 4
.global draw_points, draw_color
draw_points: .space 24
draw_color:  .space 4
