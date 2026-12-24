@ =============================================================================
@ USB mouse: signed delta integration, screen clipping and RGB565 crosshair.
@ M4 is sole framebuffer writer; no USB or laptop processing of coordinates.
@ =============================================================================
.include "include/cortex.m4.inc"
.include "include/mouse.inc"

.section .text.main, "ax", %progbits
.global main
.type main, %function
.thumb_func
main:
    ldr     r4, =MOUSE_MAILBOX
    ldr     r5, =MOUSE_MAGIC
.Lready:
    ldr     r0, [r4]
    cmp     r0, r5
    bne     .Lready
    dmb     sy
    ldr     r0, [r4, #MOUSE_WIDTH]
    ldr     r1, [r4, #MOUSE_HEIGHT]
    cmp     r0, #800
    bne     .Lportrait
    cmp     r1, #480
    bne     .Lidle
    b       .Lbounds
.Lportrait:
    cmp     r0, #480
    bne     .Lidle
    cmp     r1, #800
    bne     .Lidle
.Lbounds:
    ldr     r0, [r4, #MOUSE_FB]
    tst     r0, #3
    bne     .Lidle
    ldr     r1, =768000
    adds    r2, r0, r1
    bcs     .Lidle
    ldr     r1, =0x60000000
    cmp     r0, r1
    blo     .Lidle
    ldr     r1, =0x60800000
    cmp     r0, r1
    blo     .Lend
    ldr     r1, =0xc0000000
    cmp     r0, r1
    blo     .Lidle
    ldr     r1, =0xc0800000
    cmp     r0, r1
    bhs     .Lidle
.Lend:
    cmp     r2, r1
    bhi     .Lidle

    movw    r5, #400                @ current logical x
    movw    r6, #240                @ current logical y
    movs    r7, #MOUSE_RADIUS
    movs    r8, #0                  @ last consumed sequence
    movs    r9, #0                  @ previous button state
    mov     r0, r5
    mov     r1, r6
    mov     r2, r7
    bl      cursor_show

.Lwait:
    ldr     r0, [r4, #MOUSE_SEQ]
    cmp     r0, r8
    beq     .Lwait
    mov     r8, r0
    dmb     sy
    ldr     r10, [r4, #MOUSE_BUTTONS]
    ldr     r0, [r4, #MOUSE_DX]
    ldr     r1, [r4, #MOUSE_DY]
    ldr     r2, [r4, #MOUSE_WHEEL]
    orrs    r3, r0, r1
    orrs    r3, r3, r2
    bne     .Lupdate
    cmp     r10, r9
    beq     .Lack

.Lupdate:
    @ Remove transient cursor first, preserving permanent drawing.
    ldr     r0, =cursor_save
    movs    r1, #1
    bl      overlay_copy

    @ Integrate relative motion and signed wheel delta.
    ldr     r1, [r4, #MOUSE_DX]
    ldr     r2, [r4, #MOUSE_DY]
    add     r0, r5, r1
    add     r1, r6, r2
    bl      mouse_clamp
    mov     r11, r0
    mov     r6, r1
    mov     r5, r11
    ldr     r0, [r4, #MOUSE_WHEEL]
    add     r7, r7, r0, lsl #1
    cmp     r7, #MOUSE_MIN_RADIUS
    it      lt
    movlt   r7, #MOUSE_MIN_RADIUS
    cmp     r7, #MOUSE_MAX_RADIUS
    it      gt
    movgt   r7, #MOUSE_MAX_RADIUS

    @ Remove menu before release or a clear. Middle press takes priority.
    tst     r9, #2
    beq     .Lmiddle
    tst     r10, #2
    beq     .Lhide_menu
    tst     r10, #4
    beq     .Lmiddle
    tst     r9, #4
    bne     .Lmiddle
.Lhide_menu:
    ldr     r0, =menu_save
    movs    r1, #1
    bl      overlay_copy
.Lmiddle:
    tst     r10, #4
    beq     .Lleft
    tst     r9, #4
    bne     .Lmenu
    bl      mouse_clear
    @ If right stays down, menu must be re-created after the clear.
    bic     r9, r9, #2
    b       .Lmenu
.Lleft:
    tst     r10, #2                 @ menu has priority over drawing
    bne     .Lmenu
    tst     r10, #1
    beq     .Lmenu
    mov     r0, r5
    mov     r1, r6
    movw    r2, #0x07e0
    mov     r3, r7
    bl      mouse_cross
.Lmenu:
    tst     r10, #2
    beq     .Lcursor
    tst     r9, #2
    bne     .Lcursor
    mov     r0, r5
    mov     r1, r6
    bl      menu_show
.Lcursor:
    mov     r0, r5
    mov     r1, r6
    mov     r2, r7
    bl      cursor_show
    mov     r9, r10
.Lack:
    dsb     sy                      @ all pixel writes before ACK
    str     r8, [r4, #MOUSE_ACK]
    dsb     sy
    b       .Lwait
.Lidle:
    wfi
    b       .Lidle
.size main, .-main
.ltorg

@ Signed x/y in r0/r1, return clamped coordinates.
.global mouse_clamp
.type mouse_clamp, %function
.thumb_func
mouse_clamp:
    cmp     r0, #0
    it      lt
    movlt   r0, #0
    movw    r2, #MOUSE_X_MAX
    cmp     r0, r2
    it      gt
    movwgt  r0, #MOUSE_X_MAX
    cmp     r1, #0
    it      lt
    movlt   r1, #0
    movw    r2, #MOUSE_Y_MAX
    cmp     r1, r2
    it      gt
    movwgt  r1, #MOUSE_Y_MAX
    bx      lr
.size mouse_clamp, .-mouse_clamp

@ r0=x, r1=y, r2=RGB565 colour, r3=radius. Cross 3 pixels thick.
@ The existing draw_fill_box implementation clips both rectangles.
.type mouse_cross, %function
.thumb_func
mouse_cross:
    push    {r4-r8, lr}
    mov     r4, r0
    mov     r5, r1
    mov     r7, r3
    ldr     r6, =draw_color
    str     r2, [r6]
    ldr     r6, =draw_points
    sub     r0, r4, r7
    sub     r1, r5, #1
    add     r2, r4, r7
    add     r3, r5, #1
    stmia   r6, {r0-r3}
    bl      draw_cmd_fillrect
    sub     r0, r4, #1
    sub     r1, r5, r7
    add     r2, r4, #1
    add     r3, r5, r7
    stmia   r6, {r0-r3}
    bl      draw_cmd_fillrect
    pop     {r4-r8, pc}
.size mouse_cross, .-mouse_cross
.ltorg

@ Clear the whole validated RGB565 framebuffer (aligned word stores).
.type mouse_clear, %function
.thumb_func
mouse_clear:
    ldr     r0, =MOUSE_MAILBOX
    ldr     r0, [r0, #MOUSE_FB]
    ldr     r1, =768000
    add     r1, r1, r0
    movs    r2, #0
.Lclear_screen:
    str     r2, [r0], #4
    cmp     r0, r1
    blo     .Lclear_screen
    bx      lr
.size mouse_clear, .-mouse_clear
.ltorg

@ r0=x, r1=y, r2=radius. Save clipped cursor rectangle, then draw white.
.type cursor_show, %function
.thumb_func
cursor_show:
    push    {r4-r8, lr}
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2
    ldr     r7, =cursor_save
    sub     r0, r4, r6
    sub     r1, r5, r6
    bl      mouse_clamp
    str     r0, [r7, #SAVE_X]
    str     r1, [r7, #SAVE_Y]
    add     r0, r4, r6
    add     r1, r5, r6
    bl      mouse_clamp
    ldr     r2, [r7, #SAVE_X]
    ldr     r3, [r7, #SAVE_Y]
    subs    r0, r0, r2
    adds    r0, #1
    subs    r1, r1, r3
    adds    r1, #1
    str     r0, [r7, #SAVE_W]
    str     r1, [r7, #SAVE_H]
    mov     r0, r7
    movs    r1, #0
    bl      overlay_copy
    mov     r0, r4
    mov     r1, r5
    movw    r2, #0xffff
    mov     r3, r6
    bl      mouse_cross
    pop     {r4-r8, pc}
.size cursor_show, .-cursor_show

@ r0=x, r1=y. Anchor menu next to pointer, entirely inside display.
.type menu_show, %function
.thumb_func
menu_show:
    push    {r4-r8, lr}
    adds    r4, r0, #12
    adds    r5, r1, #12
    movw    r2, #(800-MENU_WIDTH)
    cmp     r4, r2
    it      hi
    movhi   r4, r2
    movw    r2, #(480-MENU_HEIGHT)
    cmp     r5, r2
    it      hi
    movhi   r5, r2
    ldr     r6, =menu_save
    str     r4, [r6, #SAVE_X]
    str     r5, [r6, #SAVE_Y]
    movs    r0, #MENU_WIDTH
    str     r0, [r6, #SAVE_W]
    movs    r0, #MENU_HEIGHT
    str     r0, [r6, #SAVE_H]
    mov     r0, r6
    movs    r1, #0
    bl      overlay_copy

    ldr     r6, =draw_points
    ldr     r7, =draw_color
    movw    r0, #0x2108
    str     r0, [r7]
    mov     r0, r4
    mov     r1, r5
    add     r2, r4, #(MENU_WIDTH-1)
    add     r3, r5, #(MENU_HEIGHT-1)
    stmia   r6, {r0-r3}
    bl      draw_cmd_fillrect
    movw    r0, #0xffff
    str     r0, [r7]
    bl      draw_cmd_rect

    add     r4, #4
    add     r5, #3
    ldr     r8, =menu_lines
.Lmenu_line:
    ldr     r3, [r8], #4
    cbz     r3, .Lmenu_done
    mov     r0, r4
    mov     r1, r5
    movs    r2, #1
    stmia   r6, {r0-r3}
    bl      draw_cmd_text
    adds    r5, #8
    b       .Lmenu_line
.Lmenu_done:
    pop     {r4-r8, pc}
.size menu_show, .-menu_show
.ltorg

@ r0=clipped save descriptor, r1=0 capture / 1 restore.
@ Use only aligned SDRAM word reads/writes. The saved pixel buffer lives
@ in internal D2 SRAM, which supports ordinary halfword accesses.
@ Logical x advances by 2 (landscape) or 960 (native portrait) bytes;
@ logical y advances by 1600 or -2 bytes.
.type overlay_copy, %function
.thumb_func
overlay_copy:
    push    {r4-r11, r12, lr}
    mov     r4, r1
    ldr     r6, [r0, #SAVE_W]
    ldr     r7, [r0, #SAVE_H]
    add     r5, r0, #SAVE_PIXELS
    ldr     r1, [r0, #SAVE_X]
    ldr     r2, [r0, #SAVE_Y]
    ldr     r3, =MOUSE_MAILBOX
    ldr     r10, [r3, #MOUSE_FB]
    ldr     r0, [r3, #MOUSE_WIDTH]
    cmp     r0, #480
    bne     .Loverlay_landscape
    movw    r3, #479
    sub     r2, r3, r2
    mla     r1, r1, r0, r2
    movw    r8, #960
    mvn     r9, #1
    b       .Loverlay_address
.Loverlay_landscape:
    mla     r1, r2, r0, r1
    movs    r8, #2
    movw    r9, #1600
.Loverlay_address:
    add     r10, r10, r1, lsl #1
.Loverlay_row:
    mov     r11, r10
    mov     r12, r6
.Loverlay_pixel:
    bic     r0, r11, #3
    ldr     r2, [r0]
    cmp     r4, #0
    bne     .Loverlay_restore
    tst     r11, #2
    it      ne
    lsrne   r2, r2, #16
    strh    r2, [r5], #2
    b       .Loverlay_next
.Loverlay_restore:
    ldrh    r3, [r5], #2
    tst     r11, #2
    ite     eq
    bfieq   r2, r3, #0, #16
    bfine   r2, r3, #16, #16
    str     r2, [r0]
.Loverlay_next:
    add     r11, r11, r8
    subs    r12, #1
    bne     .Loverlay_pixel
    add     r10, r10, r9
    subs    r7, #1
    bne     .Loverlay_row
    pop     {r4-r11, r12, pc}
.size overlay_copy, .-overlay_copy
.ltorg

.section .rodata.mouse, "a", %progbits
.balign 4
menu_lines:
    .word menu_title, menu_left, menu_wheel, menu_middle, 0
menu_title:  .asciz "MOUSE"
menu_left:   .asciz "LEFT: DRAW"
menu_wheel:  .asciz "WHEEL: SIZE"
menu_middle: .asciz "MID: CLEAR"

.section .bss.mouse_overlay, "aw", %nobits
.balign 4
cursor_save:
    .space SAVE_PIXELS + 2*(2*MOUSE_MAX_RADIUS+1)*(2*MOUSE_MAX_RADIUS+1)
.balign 4
menu_save:
    .space SAVE_PIXELS + 2*MENU_WIDTH*MENU_HEIGHT
