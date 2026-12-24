@ ============================================================
@ Minimal shared ARMv7E-M startup, assembled once for each CPU.
@ No runtime, clock or peripheral initialization; IRQs stay masked.
@ ============================================================
.syntax unified
.thumb

.section .isr_vector, "a", %progbits
.balign 1024
.global vector_table
vector_table:
    .word __stack_top
    .word reset_handler
    .rept 14
    .word default_handler
    .endr
    .rept 150
    .word default_handler
    .endr

.section .text.reset_handler, "ax", %progbits
.global reset_handler
.thumb_func
.type reset_handler, %function
reset_handler:
    cpsid i

    @ Establish this image's stack and vector table.
    ldr r0, =__stack_top
    msr msp, r0
    movs r0, #0
    msr control, r0
    isb
    ldr r0, =0xe000ed08             @ SCB VTOR
    ldr r1, =vector_table
    str r1, [r0]
    ldr r0, =0xe000e010             @ SysTick CTRL
    movs r1, #0
    str r1, [r0]
    dsb sy
    isb

    @ Copy initialized data from flash into core-local RAM.
    ldr r0, =__data_load
    ldr r1, =__data_start
    ldr r2, =__data_end
.Lcopy:
    cmp r1, r2
    bhs .Lzero_init
    ldr r3, [r0], #4
    str r3, [r1], #4
    b .Lcopy

.Lzero_init:
    ldr r1, =__bss_start
    ldr r2, =__bss_end
    movs r3, #0
.Lzero:
    cmp r1, r2
    bhs .Lrun
    str r3, [r1], #4
    b .Lzero

.Lrun:
    bl main
.Lidle:
    wfi
    b .Lidle
.size reset_handler, .-reset_handler
.ltorg

.section .text.default_handler, "ax", %progbits
.thumb_func
.type default_handler, %function
default_handler:
    b default_handler
.size default_handler, .-default_handler
