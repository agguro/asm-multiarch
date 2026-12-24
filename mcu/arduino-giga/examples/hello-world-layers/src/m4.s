@ ============================================================
@ Cortex-M4: read the one-time descriptor and draw to layer 2.
@ No Mbed, no display initialization, no RPC.
@ ============================================================
.include "include/cortex.m4.inc"
.include "include/shared-framebuffer.inc"

.section .rodata.shared_m4, "a", %progbits
message:
    .asciz "hello from m4"

.section .text.main, "ax", %progbits
.global main
.type main, %function
.thumb_func
main:
    push    {r4, lr}

    ldr     r4, =SHARED_FB_MAILBOX
    ldr     r0, [r4, #SHARED_FB_MAGIC_OFFSET]
    ldr     r1, =SHARED_FB_MAGIC
    cmp     r0, r1
    bne     .Ldone

    dmb     sy
    ldr     r0, [r4, #SHARED_FB_ADDR_OFFSET]
    ldr     r1, [r4, #SHARED_FB_PITCH_OFFSET]
    ldr     r2, [r4, #SHARED_FB_WIDTH_OFFSET]
    ldr     r3, [r4, #SHARED_FB_HEIGHT_OFFSET]

    bl      shared_fb_validate
    cmp     r0, #0
    beq     .Ldone

    @ Clear only the M4 layer; the M7 text must remain visible.
    bl      shared_fb_clear

    ldr     r0, [r4, #SHARED_FB_ADDR_OFFSET]
    ldr     r1, [r4, #SHARED_FB_PITCH_OFFSET]
    ldr     r2, =message
    movs    r3, #96
    bl      shared_fb_text
    dsb     sy

.Ldone:
    pop     {r4, pc}
.size main, .-main
.ltorg
