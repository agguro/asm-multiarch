@ ============================================================
@ Cortex-M7 application (starts M4, then returns to idle)
@ ============================================================
.include "include/cortex.m7.inc"

.section .text.main, "ax", %progbits
.global main
.thumb_func
.type main, %function
main:
    push {r4, lr}
    bl   boot_m4
    pop  {r4, pc}
.size main, .-main
