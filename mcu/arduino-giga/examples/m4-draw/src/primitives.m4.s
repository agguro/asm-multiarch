@ ============================================================
@ SPDX-License-Identifier: Apache-2.0
@ M4 graphics primitives. All dimensions in landscape pixels.
@ Only aligned 32-bit SDRAM accesses; clipping before writes.
@ ============================================================
.include "include/cortex.m4.inc"
.include "include/draw.inc"

.section .text.draw_primitives, "ax", %progbits

@ Load command parameters and dispatch to the drawing routines.
.macro DRAW_WRAPPER name, target, square=0
.global \name
.type \name, %function
.thumb_func
\name:
    ldr     r12, =draw_points
    ldm     r12, {r0-r3}
.if \square
    subs    r2, #1
    add     r3, r1, r2
    add     r2, r0, r2
.endif
    b       \target
.size \name, .-\name
.endm

DRAW_WRAPPER draw_cmd_rect,       draw_rect
DRAW_WRAPPER draw_cmd_fillrect,   draw_fill_box
DRAW_WRAPPER draw_cmd_square,     draw_rect, 1
DRAW_WRAPPER draw_cmd_fillsquare, draw_fill_box, 1
DRAW_WRAPPER draw_cmd_circle,     draw_circle
DRAW_WRAPPER draw_cmd_fillcircle, draw_fillcircle
DRAW_WRAPPER draw_cmd_text,       draw_text

.global draw_cmd_pixel
.type draw_cmd_pixel, %function
.thumb_func
draw_cmd_pixel:
    ldr     r3, =draw_points
    ldm     r3, {r0-r1}
    ldr     r2, =draw_color
    ldr     r2, [r2]
    b       draw_pixel
.size draw_cmd_pixel, .-draw_cmd_pixel
.ltorg

@ r0,r1,r2,r3 = inclusive corners, signed, either order.
@ Normalize and clip in logical coordinates, then transform to native.
@ Write one native row at a time; whole aligned words for interior pairs.
.type draw_fill_box, %function
.thumb_func
draw_fill_box:
    push    {r4-r11, r12, lr}
    cmp     r0, r2
    ble     .Lbox_x_ordered
    mov     r4, r0
    mov     r0, r2
    mov     r2, r4
.Lbox_x_ordered:
    cmp     r1, r3
    ble     .Lbox_y_ordered
    mov     r4, r1
    mov     r1, r3
    mov     r3, r4
.Lbox_y_ordered:
    cmp     r2, #0
    blt     .Lbox_done
    cmp     r3, #0
    blt     .Lbox_done
    cmp     r0, #800
    bge     .Lbox_done
    cmp     r1, #480
    bge     .Lbox_done
    cmp     r0, #0
    it      lt
    movlt   r0, #0
    cmp     r1, #0
    it      lt
    movlt   r1, #0
    cmp     r2, #800
    blo     .Lbox_x_clip
    movw    r2, #799
.Lbox_x_clip:
    cmp     r3, #480
    blo     .Lbox_y_clip
    movw    r3, #479
.Lbox_y_clip:
    ldr     r4, =DRAW_MAILBOX
    ldr     r5, [r4, #DRAW_WIDTH]
    ldr     r4, [r4, #DRAW_FB]
    cmp     r5, #480
    bne     .Lbox_native
    @ Native corners: (479-y1,x0), (479-y0,x1).
    movw    r6, #479
    sub     r7, r6, r3
    sub     r3, r6, r1
    mov     r1, r0
    mov     r0, r7
    mov     r7, r2
    mov     r2, r3
    mov     r3, r7
.Lbox_native:
    sub     r8, r2, r0
    adds    r8, #1                  @ pixels in native row
    sub     r9, r3, r1
    adds    r9, #1                  @ native rows
    mla     r0, r1, r5, r0
    add     r4, r4, r0, lsl #1       @ first native pixel address
    lsls    r5, #1                  @ native row pitch
    ldr     r10, =draw_color
    ldr     r10, [r10]
    orr     r11, r10, r10, lsl #16   @ pair of RGB565 pixels
.Lbox_row:
    mov     r0, r4
    mov     r1, r8
    tst     r0, #2
    beq     .Lbox_pairs
    sub     r2, r0, #2
    ldr     r3, [r2]
    bfi     r3, r10, #16, #16
    str     r3, [r2]
    adds    r0, #2
    subs    r1, #1
.Lbox_pairs:
    cmp     r1, #2
    blo     .Lbox_tail
    str     r11, [r0], #4
    subs    r1, #2
    b       .Lbox_pairs
.Lbox_tail:
    cbz     r1, .Lbox_next_row
    ldr     r3, [r0]
    bfi     r3, r10, #0, #16
    str     r3, [r0]
.Lbox_next_row:
    add     r4, r4, r5
    subs    r9, #1
    bne     .Lbox_row
.Lbox_done:
    pop     {r4-r11, r12, pc}
.size draw_fill_box, .-draw_fill_box
.ltorg

@ Rectangular outline; clipping each original edge independently.
.type draw_rect, %function
.thumb_func
draw_rect:
    push    {r4-r8, lr}
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2
    mov     r7, r3
    mov     r3, r5
    bl      draw_fill_box
    mov     r0, r4
    mov     r1, r7
    mov     r2, r6
    mov     r3, r7
    bl      draw_fill_box
    mov     r0, r4
    mov     r1, r5
    mov     r2, r4
    mov     r3, r7
    bl      draw_fill_box
    mov     r0, r6
    mov     r1, r5
    mov     r2, r6
    mov     r3, r7
    bl      draw_fill_box
    pop     {r4-r8, pc}
.size draw_rect, .-draw_rect

@ Plot all octants of a midpoint circle. draw_pixel clips signed x/y.
.macro CIRCLE_PIXEL opx, dx, opy, dy
    \opx    r0, r4, \dx
    \opy    r1, r5, \dy
    mov     r2, r9
    bl      draw_pixel
.endm

@ r0=cx, r1=cy, r2=radius. Integer midpoint circle.
.type draw_circle, %function
.thumb_func
draw_circle:
    push    {r4-r9, r12, lr}
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2                  @ x = radius
    movs    r7, #0                  @ y = 0
    rsb     r8, r6, #1              @ decision = 1 - r
    ldr     r9, =draw_color
    ldr     r9, [r9]
.Lcircle_octants:
    CIRCLE_PIXEL add, r6, add, r7
    CIRCLE_PIXEL sub, r6, add, r7
    CIRCLE_PIXEL add, r6, sub, r7
    CIRCLE_PIXEL sub, r6, sub, r7
    CIRCLE_PIXEL add, r7, add, r6
    CIRCLE_PIXEL sub, r7, add, r6
    CIRCLE_PIXEL add, r7, sub, r6
    CIRCLE_PIXEL sub, r7, sub, r6
    adds    r7, #1
    cmp     r8, #0
    blt     .Lcircle_increment
    subs    r6, #1
    sub     r0, r7, r6
    add     r8, r8, r0, lsl #1
    adds    r8, #1
    b       .Lcircle_test
.Lcircle_increment:
    add     r8, r8, r7, lsl #1
    adds    r8, #1
.Lcircle_test:
    cmp     r6, r7
    bge     .Lcircle_octants
    pop     {r4-r9, r12, pc}
.size draw_circle, .-draw_circle
.ltorg

@ r0=cx, r1=cy, r2=radius. Exact integer disk (dx^2+dy^2 <= r^2).
@ Choose contiguous native spans: logical vertical on portrait.
.type draw_fillcircle, %function
.thumb_func
draw_fillcircle:
    push    {r4-r11, r12, lr}
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2
    mov     r7, r2                  @ decreasing half-span
    movs    r8, #0                  @ increasing offset
    mul     r9, r2, r2
    ldr     r10, =DRAW_MAILBOX
    ldr     r10, [r10, #DRAW_WIDTH]
.Ldisk_extent:
    mul     r0, r7, r7
    mla     r0, r8, r8, r0
    cmp     r0, r9
    bls     .Ldisk_span
    subs    r7, #1
    b       .Ldisk_extent
.Ldisk_span:
    cmp     r10, #480
    bne     .Ldisk_horizontal
    add     r0, r4, r8
    sub     r1, r5, r7
    mov     r2, r0
    add     r3, r5, r7
    bl      draw_fill_box
    cmp     r8, #0
    beq     .Ldisk_next
    sub     r0, r4, r8
    sub     r1, r5, r7
    mov     r2, r0
    add     r3, r5, r7
    bl      draw_fill_box
    b       .Ldisk_next
.Ldisk_horizontal:
    sub     r0, r4, r7
    add     r1, r5, r8
    add     r2, r4, r7
    mov     r3, r1
    bl      draw_fill_box
    cmp     r8, #0
    beq     .Ldisk_next
    sub     r0, r4, r7
    sub     r1, r5, r8
    add     r2, r4, r7
    mov     r3, r1
    bl      draw_fill_box
.Ldisk_next:
    adds    r8, #1
    cmp     r8, r6
    bls     .Ldisk_extent
    pop     {r4-r11, r12, pc}
.size draw_fillcircle, .-draw_fillcircle
.ltorg

@ Outline triangle: three canonicalized Bresenham segments.
.global draw_cmd_triangle
.type draw_cmd_triangle, %function
.thumb_func
draw_cmd_triangle:
    push    {r4, lr}
    ldr     r4, =draw_points
    ldm     r4, {r0-r3}
    bl      draw_line
    add     r12, r4, #8
    ldm     r12, {r0-r3}
    bl      draw_line
    ldrd    r0, r1, [r4, #16]
    ldrd    r2, r3, [r4]
    bl      draw_line
    pop     {r4, pc}
.size draw_cmd_triangle, .-draw_cmd_triangle
.ltorg

@ Edge cross product (b-a) x (p-a).
@ r0=x, r1=y, r2=vertex A pointer, r3=vertex B pointer.
.type draw_edge, %function
.thumb_func
draw_edge:
    push    {r4-r7, lr}
    ldm     r2, {r4-r5}
    ldm     r3, {r6-r7}
    subs    r0, r0, r4
    subs    r1, r1, r5
    subs    r6, r6, r4
    subs    r7, r7, r5
    mul     r1, r6, r1
    mls     r0, r7, r0, r1
    pop     {r4-r7, pc}
.size draw_edge, .-draw_edge

@ Triangle rasterization using oriented integer edge functions.
@ For each row, find the contiguous covered span. Both windings accepted.
@ Degenerate triangles draw their three outline segments.
.global draw_cmd_filltriangle
.type draw_cmd_filltriangle, %function
.thumb_func
draw_cmd_filltriangle:
    push    {r4-r11, r12, lr}
    sub     sp, #8
    ldr     r10, =draw_points
    ldrd    r0, r1, [r10, #16]
    mov     r2, r10
    add     r3, r10, #8
    bl      draw_edge
    cmp     r0, #0
    beq     .Ltri_degenerate
    mov     r11, r0                 @ winding sign
    ldrd    r6, r5, [r10]
    mov     r7, r6                  @ min/max X
    mov     r8, r5                  @ max Y; r5 min Y
    movs    r9, #8
.Ltri_bounds:
    ldr     r0, [r10, r9]
    cmp     r0, r6
    it      lo
    movlo   r6, r0
    cmp     r0, r7
    it      hi
    movhi   r7, r0
    add     r1, r10, r9
    ldr     r0, [r1, #4]
    cmp     r0, r5
    it      lo
    movlo   r5, r0
    cmp     r0, r8
    it      hi
    movhi   r8, r0
    adds    r9, #8
    cmp     r9, #24
    blo     .Ltri_bounds
.Ltri_row:
    mvn     r9, #0                 @ first covered pixel or -1
    mov     r4, r6
.Ltri_pixel:
    mov     r0, r4
    mov     r1, r5
    mov     r2, r10
    add     r3, r10, #8
    bl      draw_edge
    cmp     r0, #0
    beq     .Ltri_edge2
    eors    r0, r0, r11
    bmi     .Ltri_outside
.Ltri_edge2:
    mov     r0, r4
    mov     r1, r5
    add     r2, r10, #8
    add     r3, r10, #16
    bl      draw_edge
    cmp     r0, #0
    beq     .Ltri_edge3
    eors    r0, r0, r11
    bmi     .Ltri_outside
.Ltri_edge3:
    mov     r0, r4
    mov     r1, r5
    add     r2, r10, #16
    mov     r3, r10
    bl      draw_edge
    cmp     r0, #0
    beq     .Ltri_inside
    eors    r0, r0, r11
    bmi     .Ltri_outside
.Ltri_inside:
    cmp     r9, #0
    it      mi
    movmi   r9, r4
    str     r4, [sp]               @ last covered pixel
    b       .Ltri_next_pixel
.Ltri_outside:
    cmp     r9, #0
    bpl     .Ltri_span             @ convex; no additional covered pixels
.Ltri_next_pixel:
    adds    r4, #1
    cmp     r4, r7
    bls     .Ltri_pixel
.Ltri_span:
    cmp     r9, #0
    bmi     .Ltri_next_row
    mov     r0, r9
    mov     r1, r5
    ldr     r2, [sp]
    mov     r3, r5
    bl      draw_fill_box
.Ltri_next_row:
    adds    r5, #1
    cmp     r5, r8
    bls     .Ltri_row
    b       .Ltri_done
.Ltri_degenerate:
    bl      draw_cmd_triangle
.Ltri_done:
    add     sp, #8
    pop     {r4-r11, r12, pc}
.size draw_cmd_filltriangle, .-draw_cmd_filltriangle
.ltorg

@ r0=x, r1=y, r2=integer scale, r3=NUL-terminated ASCII text.
@ 5x7 glyphs, one-column spacing, transparent background, no wrap.
.type draw_text, %function
.thumb_func
draw_text:
    push    {r4-r11, r12, lr}
    sub     sp, #8
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2
    mov     r7, r3
    ldr     r8, =draw_font
.Ltext_glyph:
    cmp     r4, #800
    bhs     .Ltext_done
    ldrb    r0, [r7], #1
    cmp     r0, #0
    beq     .Ltext_done
    subs    r0, #32
    movs    r1, #7
    mla     r9, r0, r1, r8
    movs    r10, #0                 @ glyph row
.Ltext_row:
    ldrb    r11, [r9, r10]
    movs    r0, #0
    str     r0, [sp]                @ glyph column
.Ltext_column:
    tst     r11, #16
    beq     .Ltext_next_column
    ldr     r0, [sp]
    mla     r0, r0, r6, r4
    mla     r1, r10, r6, r5
    subs    r2, r6, #1
    add     r3, r1, r2
    add     r2, r0, r2
    bl      draw_fill_box
.Ltext_next_column:
    lsls    r11, #1
    ldr     r0, [sp]
    adds    r0, #1
    str     r0, [sp]
    cmp     r0, #5
    blo     .Ltext_column
    adds    r10, #1
    cmp     r10, #7
    blo     .Ltext_row
    movs    r0, #6
    mla     r4, r0, r6, r4
    b       .Ltext_glyph
.Ltext_done:
    add     sp, #8
    pop     {r4-r11, r12, pc}
.size draw_text, .-draw_text
.ltorg

.section .rodata.draw_font, "a", %progbits
draw_font:
.include "include/font5x7.inc"
.size draw_font, .-draw_font
