.section .bss
.balign 8

display:
    .space 256

.section .text
.global setup
.global loop

.thumb_func
setup:
    push    {r4, lr}

    @ Construct display object
    ldr     r4, =display
    mov     r0, r4
    bl      _ZN15GigaDisplay_GFXC1Ev

    @ Initialize display
    mov     r0, r4
    bl      _ZN15GigaDisplay_GFX5beginEv

    @ Landscape orientation
    mov     r0, r4
    movs    r1, #1
    bl      _ZN12Adafruit_GFX11setRotationEh

    @ Black background
    mov     r0, r4
    movs    r1, #0
    bl      _ZN15GigaDisplay_GFX10fillScreenEt

    @ Text size
    mov     r0, r4
    movs    r1, #3
    bl      _ZN12Adafruit_GFX11setTextSizeEh

    @ Print message
    mov     r0, r4
    ldr     r1, =message
    bl      _ZN7arduino5Print5printEPKc

    pop     {r4, pc}

.thumb_func
loop:
    bx      lr

.ltorg
