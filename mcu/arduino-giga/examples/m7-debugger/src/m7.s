@ =============================================================================
@ M7 register monitor - display initialization and known-register test workload.
@ SPDX-License-Identifier: Apache-2.0
@ Display handover adapted from examples/m4-draw/src/m7.s.
@ =============================================================================
.include "include/cortex.m7.inc"
.include "include/stm32h747.inc"
.include "include/draw.inc"
.include "include/debug.inc"

.section .bss.debug, "aw", %nobits
.balign 8
display:      .space 256
debug_ready:  .space 4
debug_last:   .space 4
debug_count:  .space 4
debug_phase:  .space 4
.global debug_steps
debug_steps:  .space 4

.section .text.setup, "ax", %progbits
.global setup
.type setup, %function
.thumb_func
setup:
    push    {r4-r8, lr}

    @ Initialize the same tested display driver used by hello-world.
    ldr     r0, =display
    bl      _ZN15GigaDisplay_GFXC1Ev
    ldr     r0, =display
    bl      _ZN15GigaDisplay_GFX5beginEv

    @ Obtain actual native RGB565 framebuffer and dimensions.
    bl      _Z24dsi_getActiveFrameBufferv
    mov     r4, r0
    bl      _Z19dsi_getDisplayXSizev
    mov     r6, r0
    bl      _Z19dsi_getDisplayYSizev
    mov     r7, r0

    @ Only the two supported GIGA display geometries are accepted.
    cmp     r6, #480
    bne     .Lnative_landscape
    cmp     r7, #800
    bne     .Linvalid
    b       .Ldimensions_ok
.Lnative_landscape:
    cmp     r6, #800
    bne     .Linvalid
    cmp     r7, #480
    bne     .Linvalid

.Ldimensions_ok:
    @ Native row pitch = width * 2. Require word-aligned storage
    @ for the full-screen clear.
    tst     r4, #3
    bne     .Linvalid
    lsls    r5, r6, #1
    mul     r1, r5, r7
    adds    r2, r4, r1
    bcs     .Linvalid

    @ Validate the entire framebuffer against external SDRAM.
    ldr     r0, =0x60000000
    ldr     r3, =0x60800000
    cmp     r4, r0
    blo     .Linvalid
    cmp     r4, r3
    blo     .Lcheck_end
    ldr     r0, =0xc0000000
    ldr     r3, =0xc0800000
    cmp     r4, r0
    blo     .Linvalid
    cmp     r4, r3
    bhs     .Linvalid
.Lcheck_end:
    cmp     r2, r3
    bhi     .Linvalid

    @ Black background: clear every RGB565 pixel.
    mov     r0, r4
    movs    r3, #0
.Lclear:
    str     r3, [r0], #4
    cmp     r0, r2
    blo     .Lclear

    @ Transfer ownership: no M7 framebuffer access after this point.
    mov     r0, r4
    ldr     r1, =DRAW_FRAME
    ldr     r2, =DRAW_CLEAN_INVALIDATE
    bl      debug_cache

    ldr     r0, =RCC_AHB2ENR
    ldr     r1, [r0]
    orr     r1, r1, #RCC_D2_SRAM_ENABLE
    str     r1, [r0]
    ldr     r1, [r0]
    dsb     sy

    ldr     r8, =DEBUG_MAILBOX
    mov     r0, r8
    movs    r1, #48
    movs    r2, #0
.Lzero_mailbox:
    str     r2, [r0], #4
    subs    r1, #1
    bne     .Lzero_mailbox
    str     r4, [r8, #DEBUG_FB]
    str     r6, [r8, #DEBUG_WIDTH]
    str     r7, [r8, #DEBUG_HEIGHT]
    ldr     r1, =DEBUG_MAGIC
    str     r1, [r8]
    mov     r0, r8
    movs    r1, #192
    ldr     r2, =DRAW_CLEAN
    bl      debug_cache
    bl      boot_m4
    ldr     r0, =debug_ready
    movs    r1, #1
    str     r1, [r0]
    bl      debug_keyboard_begin
.Linvalid:
    pop     {r4-r8, pc}
.size setup, .-setup
.ltorg

@ The running program executes one actual demo instruction per second.
@ F10 while paused executes one queued instruction and publishes one snapshot.
.section .text.loop, "ax", %progbits
.global loop
.type loop, %function
.thumb_func
loop:
    push    {r3-r11, lr}
    ldr     r0, =debug_ready
    ldr     r0, [r0]
    cmp     r0, #0
    beq     .Lexit
    bl      debug_keyboard_poll
    ldr     r4, =DEBUG_MAILBOX
    ldr     r5, [r4, #DEBUG_STATE]
    cmp     r5, #DEBUG_PAUSED
    bne     .Lrunning
    ldr     r0, =debug_steps
    ldr     r0, [r0]
    cmp     r0, #0
    beq     .Lexit
    b       .Lavailable
.Lrunning:
    bl      millis
    ldr     r1, =debug_last
    ldr     r2, [r1]
    subs    r2, r0, r2
    cmp     r2, #1000
    blo     .Lexit
.Lavailable:
    @ Never execute a step before the previous snapshot was consumed.
    add     r0, r4, #DEBUG_ACK
    movs    r1, #32
    ldr     r2, =DRAW_INVALIDATE
    bl      debug_cache
    ldr     r0, [r4, #DEBUG_ACK]
    ldr     r1, [r4, #DEBUG_SEQ]
    cmp     r0, r1
    bne     .Lexit
    cmp     r5, #DEBUG_PAUSED
    bne     .Lset_time
    ldr     r0, =debug_steps
    ldr     r1, [r0]
    subs    r1, #1
    str     r1, [r0]
.Lset_time:
    bl      millis
    ldr     r1, =debug_last
    str     r0, [r1]

    @ Restore the persistent test value, select the next real instruction.
    ldr     r1, =debug_phase
    ldr     r12, [r1]
    add     r2, r12, #1
    and     r2, r2, #3
    str     r2, [r1]
    ldr     r1, =debug_count
    ldr     r0, [r1]
    ldr     r1, =0x11111111
    ldr     r2, =0x22222222
    ldr     r3, =0x33333333
    ldr     r4, =0x44444444
    ldr     r5, =0x55555555
    ldr     r6, =0x66666666
    ldr     r7, =0x77777777
    ldr     r8, =0x88888888
    ldr     r9, =0x99999999
    ldr     r10, =0xaaaaaaaa
    ldr     r11, =0xbbbbbbbb
    cmp     r12, #0
    beq     .Lprep0
    cmp     r12, #1
    beq     .Lprep1
    cmp     r12, #2
    beq     .Lprep2
    b       .Lprep3

    @ Fixed-width instruction followed directly by BL debug_snapshot.
    @ PC in the snapshot is LR - 8: the actual completed demo instruction.
.macro DEMO_STEP index, opcode, immediate
.Lprep\index:
    ldr     r12, =0xcccccccc
    cmp     r0, r0                  @ known NZCV; demo ops do not alter flags
.global debug_instruction_\index
debug_instruction_\index:
    \opcode r0, r0, #\immediate
    bl      debug_snapshot
.Lafter\index:
    .if (.Lafter\index - debug_instruction_\index) != 8
    .error "Unexpected demo instruction/BL width"
    .endif
    b       .Lsave
.endm

    DEMO_STEP 0, add.w, 1
    DEMO_STEP 1, add.w, 2
    DEMO_STEP 2, sub.w, 1
    DEMO_STEP 3, add.w, 1

.Lsave:
    ldr     r1, =debug_count
    str     r0, [r1]
.Lexit:
    pop     {r3-r11, pc}
.size loop, .-loop
.ltorg

@ r0=start, r1=bytes, r2=SCB cache operation.
.global debug_cache
.type debug_cache, %function
.thumb_func
debug_cache:
    dsb     sy
    ldr     r3, =DRAW_CCR
    ldr     r3, [r3]
    tst     r3, #0x10000
    beq     .Lcache_done
    add     r1, r1, r0
    adds    r1, #31
    bic     r1, r1, #31
    bic     r0, r0, #31
.Lcache:
    cmp     r0, r1
    bhs     .Lcache_done
    str     r0, [r2]
    adds    r0, #32
    b       .Lcache
.Lcache_done:
    dsb     sy
    isb
    bx      lr
.size debug_cache, .-debug_cache
.ltorg

