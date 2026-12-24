@ =============================================================================
@ Cortex-M4: Bluetooth LE status display and number formatting.
@ =============================================================================
.include "include/cortex.m4.inc"
.include "include/ble.inc"

.section .text.main, "ax", %progbits
.global main
.type main, %function
.thumb_func
main:
    ldr     r4, =BLE_MAILBOX
    ldr     r5, =BLE_MAGIC
.Lready:
    ldr     r0, [r4]
    cmp     r0, r5
    bne     .Lready
    dmb     sy
    ldr     r0, [r4, #BLE_WIDTH]
    ldr     r1, [r4, #BLE_HEIGHT]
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
    ldr     r0, [r4, #BLE_FB]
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

    bl      ble_layout
    movs    r5, #0
.Lwait:
    ldr     r6, [r4, #BLE_SEQ]
    cmp     r6, r5
    beq     .Lwait
    dmb     sy
    bl      ble_render
    mov     r5, r6
    dsb     sy
    str     r6, [r4, #BLE_ACK]
    dsb     sy
    b       .Lwait
.Lidle:
    wfi
    b       .Lidle
.size main, .-main
.ltorg

@ r0=x r1=y r2=scale r3=text r12=colour
.type ble_label, %function
.thumb_func
ble_label:
    push    {r4, lr}
    ldr     r4, =draw_color
    str     r12, [r4]
    ldr     r4, =draw_points
    stmia   r4, {r0-r3}
    bl      draw_cmd_text
    pop     {r4, pc}
.size ble_label, .-ble_label

@ r0/r1/r2/r3 = inclusive rectangle coordinates
.type ble_erase, %function
.thumb_func
ble_erase:
    push    {r4, lr}
    ldr     r4, =draw_points
    stmia   r4, {r0-r3}
    ldr     r4, =draw_color
    movs    r0, #0
    str     r0, [r4]
    bl      draw_cmd_fillrect
    pop     {r4, pc}
.size ble_erase, .-ble_erase

.macro BLE_LABEL x,y,scale,label,colour
    movw    r0, #\x
    movw    r1, #\y
    movs    r2, #\scale
    ldr     r3, =\label
    movw    r12, #\colour
    bl      ble_label
.endm

.type ble_layout, %function
.thumb_func
ble_layout:
    push    {r4, lr}
    BLE_LABEL 24,20,3,title,0x07ff
    BLE_LABEL 24,65,2,device,0xffff
    BLE_LABEL 24,100,2,address_label,0xffff
    BLE_LABEL 24,170,2,state_label,0xffff
    BLE_LABEL 24,250,2,message_label,0xffff
    BLE_LABEL 24,345,2,count_label,0xffff
    BLE_LABEL 24,195,3,starting,0xffe0
    pop     {r4, pc}
.size ble_layout, .-ble_layout
.ltorg

@ All request fields remain stable until main acknowledges.
.type ble_render, %function
.thumb_func
ble_render:
    push    {r4-r8, lr}
    ldr     r4, =BLE_MAILBOX
    movs    r0, #24
    movs    r1, #125
    movw    r2, #479
    movs    r3, #159
    bl      ble_erase
    movs    r0, #24
    movs    r1, #195
    movw    r2, #479
    movs    r3, #220
    bl      ble_erase
    movs    r0, #24
    movw    r1, #280
    movw    r2, #479
    movw    r3, #305
    bl      ble_erase
    movs    r0, #24
    movw    r1, #370
    movw    r2, #479
    movw    r3, #395
    bl      ble_erase

    @ Format the 17-character address locally; keep the mailbox read-only.
    add     r0, r4, #BLE_ADDRESS
    ldr     r1, =address_buffer
    movs    r2, #19
.Laddress_char:
    ldrb    r3, [r0], #1
    cbz     r3, .Laddress_end
    cmp     r3, #'a'
    blo     .Laddress_store
    cmp     r3, #'f'
    bhi     .Laddress_store
    subs    r3, #32
.Laddress_store:
    strb    r3, [r1], #1
    subs    r2, #1
    bne     .Laddress_char
.Laddress_end:
    movs    r3, #0
    strb    r3, [r1]

    BLE_LABEL 24,125,4,address_buffer,0xffff

    ldr     r6, [r4, #BLE_STATE]
    cmp     r6, #3
    it      hi
    movhi   r6, #0
    ldr     r7, =state_table
    ldr     r8, =state_colours
    ldr     r3, [r7, r6, lsl #2]
    ldr     r12, [r8, r6, lsl #2]
    movs    r0, #24
    movs    r1, #195
    movs    r2, #3
    bl      ble_label

    BLE_LABEL 24,280,3,BLE_MAILBOX+BLE_MESSAGE,0x07ff

    ldr     r0, [r4, #BLE_COUNT]
    ldr     r5, =number_buffer
    mov     r1, r5
    bl      ble_unsigned
    movs    r0, #24
    movw    r1, #370
    movs    r2, #3
    mov     r3, r5
    movw    r12, #0xffff
    bl      ble_label
    pop     {r4-r8, pc}
.size ble_render, .-ble_render
.ltorg
@ Format unsigned 32-bit value. r1 returns pointer to terminating NUL.
.global ble_unsigned
.type ble_unsigned, %function
.thumb_func
ble_unsigned:
    push    {r4-r6, lr}
    sub     sp, #16
    mov     r4, sp
    movs    r5, #0
    movs    r6, #10
.Ldigit:
    udiv    r2, r0, r6
    mls     r3, r2, r6, r0
    adds    r3, #48
    strb    r3, [r4, r5]
    adds    r5, #1
    mov     r0, r2
    cmp     r0, #0
    bne     .Ldigit
.Lreverse:
    subs    r5, #1
    ldrb    r3, [r4, r5]
    strb    r3, [r1], #1
    cmp     r5, #0
    bne     .Lreverse
    movs    r3, #0
    strb    r3, [r1]
    add     sp, #16
    pop     {r4-r6, pc}
.size ble_unsigned, .-ble_unsigned

.ltorg
.section .rodata.ble, "a", %progbits
.balign 4
state_table:   .word starting, advertising, connected, failed
state_colours: .word 0xffe0, 0xffe0, 0x07e0, 0xf800
title:         .asciz "GIGA BLUETOOTH LE"
device:        .asciz "DEVICE: GIGA-AS"
address_label: .asciz "BLE ADDRESS"
state_label:   .asciz "STATUS"
message_label: .asciz "LAST MESSAGE"
count_label:   .asciz "MESSAGES RECEIVED"
starting:      .asciz "STARTING"
advertising:   .asciz "ADVERTISING"
connected:     .asciz "CONNECTED"
failed:        .asciz "BLE INIT FAILED"

.section .bss.ble_display, "aw", %nobits
.balign 4
number_buffer: .space 16
address_buffer: .space 20
