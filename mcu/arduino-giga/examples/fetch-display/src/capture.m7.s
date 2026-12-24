@ ============================================================
@ SPDX-License-Identifier: Apache-2.0
@ Cortex-M7: publish framebuffer and relay M4 data over USB CDC.
@ USB ownership remains with the Arduino/Mbed runtime.
@ ============================================================
.include "include/cortex.m7.inc"
.include "include/stm32h747.inc"
.include "include/capture.inc"

.section .bss.capture, "aw", %nobits
.balign 4
capture_ready:  .space 4
capture_offset: .space 4
capture_header: .space 16

.section .text.capture, "ax", %progbits
.global capture_init
.type capture_init, %function
.thumb_func
@ r0 = validated framebuffer; r1 = width; r2 = height.
@ Called only after M7 has finished drawing and cleaned the SDRAM.
capture_init:
    push    {r4-r8, lr}
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2

    ldr     r0, =RCC_AHB2ENR
    ldr     r1, [r0]
    orr     r1, r1, #RCC_D2_SRAM_ENABLE
    str     r1, [r0]
    ldr     r1, [r0]
    dsb     sy

    ldr     r7, =CAP_MAILBOX
    mov     r0, r7
    movs    r1, #0
    movs    r2, #24
.Lclear_mailbox:
    str     r1, [r0], #4
    subs    r2, #1
    bne     .Lclear_mailbox
    ldr     r8, =CAP_FRAME
    str     r4, [r7, #CAP_FB]
    str     r5, [r7, #CAP_WIDTH]
    str     r6, [r7, #CAP_HEIGHT]
    str     r8, [r7, #CAP_BYTES]
    ldr     r1, =CAP_MAGIC
    str     r1, [r7]
    mov     r0, r7
    movs    r1, #96
    ldr     r2, =CAP_CLEAN
    bl      capture_cache

    ldr     r0, =capture_header
    ldr     r1, =CAP_MAGIC
    str     r1, [r0]
    str     r5, [r0, #4]
    str     r6, [r0, #8]
    str     r8, [r0, #12]
    ldr     r0, =capture_offset
    str     r8, [r0]                 @ no transfer until host sends S

    bl      boot_m4
    ldr     r0, =capture_ready
    movs    r1, #1
    str     r1, [r0]
    pop     {r4-r8, pc}
.size capture_init, .-capture_init
.ltorg

.global capture_poll
.type capture_poll, %function
.thumb_func
@ Called from loop(). One command/one USB response at a time.
@ S: start/restart a capture and return the 16-byte header.
@ N: return the next 1024 bytes plus four-byte M4 checksum.
capture_poll:
    push    {r4-r8, lr}
    ldr     r0, =capture_ready
    ldr     r0, [r0]
    cmp     r0, #0
    beq     .Lexit
    ldr     r4, =_SerialUSB
    mov     r0, r4
    bl      _ZN7arduino9USBSerial9availableEv
    cmp     r0, #0
    ble     .Lexit
    mov     r0, r4
    bl      _ZN7arduino9USBSerial4readEv
    cmp     r0, #83                  @ 'S'
    beq     .Lstart
    cmp     r0, #78                  @ 'N'
    bne     .Lexit

    ldr     r5, =capture_offset
    ldr     r6, [r5]
    ldr     r0, =CAP_FRAME
    cmp     r6, r0
    bhs     .Lexit

    ldr     r7, =CAP_MAILBOX
    ldr     r8, [r7, #CAP_REQUEST]
    add     r8, r8, #1
    cmp     r8, #0
    it      eq
    moveq   r8, #1
    str     r6, [r7, #CAP_OFFSET]
    @ Make the offset visible before publishing the new sequence.
    add     r0, r7, #CAP_REQUEST
    movs    r1, #CAP_CACHE_LINE
    ldr     r2, =CAP_CLEAN
    bl      capture_cache
    str     r8, [r7, #CAP_REQUEST]
    add     r0, r7, #CAP_REQUEST
    movs    r1, #CAP_CACHE_LINE
    ldr     r2, =CAP_CLEAN
    bl      capture_cache

    @ Do not wait forever for a missing or unresponsive M4.
    ldr     r6, =1000000
.Lwait_reply:
    add     r0, r7, #CAP_RESPONSE
    movs    r1, #CAP_CACHE_LINE
    ldr     r2, =CAP_INVALIDATE
    bl      capture_cache
    ldr     r0, [r7, #CAP_RESPONSE]
    cmp     r0, r8
    beq     .Lreply
    subs    r6, #1
    bne     .Lwait_reply
    b       .Labort
.Lreply:
    dmb     sy
    ldr     r0, [r7, #CAP_STATUS]
    cbnz    r0, .Labort
    add     r0, r7, #CAP_PAYLOAD
    movw    r1, #1056               @ 1028 rounded to cache-line size
    ldr     r2, =CAP_INVALIDATE
    bl      capture_cache

    mov     r0, r4
    add     r1, r7, #CAP_PAYLOAD
    movw    r2, #CAP_WIRE_BLOCK
    bl      _ZN7arduino9USBSerial5writeEPKhj
    movw    r1, #CAP_WIRE_BLOCK
    cmp     r0, r1
    bne     .Labort
    ldr     r0, [r5]
    add     r0, r0, #CAP_CHUNK
    str     r0, [r5]
    b       .Lexit

.Lstart:
    mov     r0, r4
    ldr     r1, =capture_header
    movs    r2, #16
    bl      _ZN7arduino9USBSerial5writeEPKhj
    cmp     r0, #16
    bne     .Lstart_failed
    ldr     r5, =capture_offset
    movs    r0, #0
    str     r0, [r5]
    b       .Lexit
.Lstart_failed:
    ldr     r5, =capture_offset
.Labort:
    ldr     r0, =CAP_FRAME
    str     r0, [r5]                 @ require a fresh S command
.Lexit:
    pop     {r4-r8, pc}
.size capture_poll, .-capture_poll
.ltorg

@ r0 = cache-line-aligned address, r1 = multiple of 32 bytes,
@ r2 = clean or invalidate register. Clobbers r0-r3 and flags.
.type capture_cache, %function
.thumb_func
capture_cache:
    dsb     sy
    ldr     r3, =CAP_CCR
    ldr     r3, [r3]
    tst     r3, #0x10000
    beq     .Lcache_done
.Lcache:
    str     r0, [r2]
    adds    r0, #CAP_CACHE_LINE
    subs    r1, #CAP_CACHE_LINE
    bne     .Lcache
.Lcache_done:
    dsb     sy
    isb
    bx      lr
.size capture_cache, .-capture_cache
.ltorg
