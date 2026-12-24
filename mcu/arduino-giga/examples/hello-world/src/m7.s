.include "include/cortex.m7.inc"

.ifdef BOOT_M4_ONLY

    .section .text
    .global setup
    .global loop

    .thumb_func
    setup:
        push    {r4, lr}
        bl      boot_m4
        pop     {r4, pc}

    .thumb_func
    loop:
        bx      lr

.else

    .section .rodata
    message:
        .asciz  "hello from m7"

    .include "include/hello-display.inc"

.endif
