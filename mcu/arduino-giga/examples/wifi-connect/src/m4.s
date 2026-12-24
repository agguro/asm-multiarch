@ =============================================================================
@ Cortex-M4: Wi-Fi status display and number formatting.
@ =============================================================================
.include "include/cortex.m4.inc"
.include "include/wifi.inc"

.section .text.main, "ax", %progbits
.global main
.type main, %function
.thumb_func
main:
    ldr     r4, =WIFI_MAILBOX
    ldr     r5, =WIFI_MAGIC
.Lready:
    ldr     r0, [r4]
    cmp     r0, r5
    bne     .Lready
    dmb     sy
    ldr     r0, [r4, #WIFI_WIDTH]
    ldr     r1, [r4, #WIFI_HEIGHT]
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
    ldr     r0, [r4, #WIFI_FB]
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

    bl      wifi_layout
    movs    r5, #0
.Lwait:
    ldr     r6, [r4, #WIFI_SEQ]
    cmp     r6, r5
    beq     .Lwait
    dmb     sy
    bl      wifi_render
    mov     r5, r6
    dsb     sy
    str     r6, [r4, #WIFI_ACK]
    dsb     sy
    b       .Lwait
.Lidle:
    wfi
    b       .Lidle
.size main, .-main
.ltorg

@ r0=x r1=y r2=scale r3=text r12=colour
.type wifi_label, %function
.thumb_func
wifi_label:
    push    {r4, lr}
    ldr     r4, =draw_color
    str     r12, [r4]
    ldr     r4, =draw_points
    stmia   r4, {r0-r3}
    bl      draw_cmd_text
    pop     {r4, pc}
.size wifi_label, .-wifi_label

@ r0/r1/r2/r3 = inclusive rectangle coordinates
.type wifi_erase, %function
.thumb_func
wifi_erase:
    push    {r4, lr}
    ldr     r4, =draw_points
    stmia   r4, {r0-r3}
    ldr     r4, =draw_color
    movs    r0, #0
    str     r0, [r4]
    bl      draw_cmd_fillrect
    pop     {r4, pc}
.size wifi_erase, .-wifi_erase

.macro WIFI_LABEL x,y,scale,label,colour
    movw    r0, #\x
    movw    r1, #\y
    movs    r2, #\scale
    ldr     r3, =\label
    movw    r12, #\colour
    bl      wifi_label
.endm

.type wifi_layout, %function
.thumb_func
wifi_layout:
    push    {r4, lr}
    WIFI_LABEL 24,20,4,title,0x07ff
    WIFI_LABEL 24,70,2,ssid_label,0xffff
    ldr     r3, =WIFI_MAILBOX + WIFI_SSID
    movs    r0, #24
    movs    r1, #92
    movs    r2, #3
    movw    r12, #0xffff
    bl      wifi_label
    WIFI_LABEL 24,140,2,state_label,0xffff
    WIFI_LABEL 24,212,2,ip_label,0xffff
    WIFI_LABEL 24,310,2,signal_label,0xffff
    WIFI_LABEL 400,310,2,attempt_label,0xffff
    WIFI_LABEL 24,400,2,raw_label,0xffff
    WIFI_LABEL 24,163,3,starting,0xffe0
    pop     {r4, pc}
.size wifi_layout, .-wifi_layout
.ltorg

@ All request fields remain stable until main acknowledges.
.type wifi_render, %function
.thumb_func
wifi_render:
    push    {r4-r8, lr}
    ldr     r4, =WIFI_MAILBOX
    ldr     r5, =number_buffer
    ldr     r6, [r4, #WIFI_STATE]
    ldr     r7, =state_table
    ldr     r8, =state_colours
    @ Erase only value rows, retaining headings and SSID.
    movs    r0, #24
    movs    r1, #163
    movw    r2, #799
    movs    r3, #183
    bl      wifi_erase
    movs    r0, #24
    movs    r1, #237
    movw    r2, #799
    movw    r3, #264
    bl      wifi_erase
    movs    r0, #24
    movw    r1, #335
    movw    r2, #799
    movw    r3, #355
    bl      wifi_erase
    movs    r0, #24
    movw    r1, #425
    movw    r2, #799
    movw    r3, #445
    bl      wifi_erase

    cmp     r6, #4
    it      hi
    movhi   r6, #0
    ldr     r3, [r7, r6, lsl #2]
    ldr     r12, [r8, r6, lsl #2]
    movs    r0, #24
    movs    r1, #163
    movs    r2, #3
    bl      wifi_label

    ldr     r0, [r4, #WIFI_IP]
    mov     r1, r5
    bl      wifi_ip_text
    movs    r0, #24
    movs    r1, #237
    movs    r2, #4
    mov     r3, r5
    movw    r12, #0xffff
    bl      wifi_label

    cmp     r6, #WIFI_CONNECTED
    beq     .Lsignal
    cmp     r6, #WIFI_DHCP
    beq     .Lsignal
    WIFI_LABEL 24,335,3,unavailable,0xffff
    b       .Lattempt
.Lsignal:
    ldr     r0, [r4, #WIFI_RSSI]
    mov     r1, r5
    bl      wifi_signed
    movs    r0, #24
    movw    r1, #335
    movs    r2, #3
    mov     r3, r5
    movw    r12, #0xffff
    bl      wifi_label
.Lattempt:
    ldr     r0, [r4, #WIFI_ATTEMPTS]
    mov     r1, r5
    bl      wifi_unsigned
    movw    r0, #400
    movw    r1, #335
    movs    r2, #3
    mov     r3, r5
    movw    r12, #0xffff
    bl      wifi_label
    ldr     r0, [r4, #WIFI_RAW]
    mov     r1, r5
    bl      wifi_unsigned
    movs    r0, #24
    movw    r1, #425
    movs    r2, #3
    mov     r3, r5
    movw    r12, #0xffff
    bl      wifi_label
    pop     {r4-r8, pc}
.size wifi_render, .-wifi_render
.ltorg

@ Format unsigned 32-bit value. r1 returns pointer to terminating NUL.
.global wifi_unsigned
.type wifi_unsigned, %function
.thumb_func
wifi_unsigned:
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
.size wifi_unsigned, .-wifi_unsigned

.global wifi_signed
.type wifi_signed, %function
.thumb_func
wifi_signed:
    cmp     r0, #0
    bge     wifi_unsigned
    movs    r2, #45
    strb    r2, [r1], #1
    rsbs    r0, r0, #0            @ INT_MIN becomes unsigned 2147483648
    b       wifi_unsigned
.size wifi_signed, .-wifi_signed

@ r0=IPv4 octets packed least-significant byte first; r1=buffer (16+).
.global wifi_ip_text
.type wifi_ip_text, %function
.thumb_func
wifi_ip_text:
    push    {r4-r6, lr}
    mov     r4, r0
    movs    r5, #4
.Loctet:
    uxtb    r0, r4
    bl      wifi_unsigned
    lsrs    r4, #8
    subs    r5, #1
    beq     .Lip_done
    movs    r0, #46
    strb    r0, [r1], #1
    b       .Loctet
.Lip_done:
    pop     {r4-r6, pc}
.size wifi_ip_text, .-wifi_ip_text
.ltorg

.section .rodata.wifi, "a", %progbits
.balign 4
state_table:
    .word starting, connecting, connected, dhcp, retry
state_colours:
    .word 0xffe0, 0xffe0, 0x07e0, 0xffe0, 0xf800
title:         .asciz "GIGA WI-FI"
ssid_label:    .asciz "NETWORK (SSID)"
state_label:   .asciz "STATUS"
ip_label:      .asciz "IPv4 ADDRESS"
signal_label:  .asciz "SIGNAL (dBm)"
attempt_label: .asciz "ATTEMPTS"
raw_label:     .asciz "ARDUINO STATUS"
starting:      .asciz "STARTING"
connecting:    .asciz "CONNECTING"
connected:     .asciz "CONNECTED"
dhcp:          .asciz "WAITING FOR IP"
retry:         .asciz "DISCONNECTED - RETRY"
unavailable:   .asciz "--"

.section .bss.wifi_display, "aw", %nobits
.balign 4
number_buffer: .space 32
