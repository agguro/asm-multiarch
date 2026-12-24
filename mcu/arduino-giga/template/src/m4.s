@ ============================================================
@ Cortex-M4 application (empty lab)
@ ============================================================
.include "include/cortex.m4.inc"

.section .text.main, "ax", %progbits
.global main
.thumb_func
.type main, %function
main:
    bx lr
.size main, .-main
