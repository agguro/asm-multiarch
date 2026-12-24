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
capture_header: .space 24
capture_session: .space 4
capture_region: .space 16       @ x, y, width, height from host
capture_start: .space 4        @ framebuffer byte offset of region
capture_row: .space 4          @ packed row bytes
capture_total: .space 4
capture_packet: .space CAP_WIRE_BLOCK
.balign 4
capture_stage: .space (32768 + 4) @ bounded upload staging plus checksum
.balign 4
capture_profile_active: .space 4
capture_profile: .space 60      @ GFT1 + seven {microseconds, calls} pairs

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
    ldr     r1, =0x32424647      @ GFB2, mailbox remains GFB1
    str     r1, [r0]
    str     r5, [r0, #4]
    str     r6, [r0, #8]
    str     r8, [r0, #12]
    movs    r1, #1              @ RGB565_LE
    str     r1, [r0, #16]
    lsls    r1, r5, #1
    str     r1, [r0, #20]
    ldr     r0, =capture_offset
    str     r8, [r0]                 @ no transfer until host sends S

    bl      boot_m4
    ldr     r0, =capture_ready
    movs    r1, #1
    str     r1, [r0]
    pop     {r4-r8, pc}
.size capture_init, .-capture_init
.ltorg


@ -----------------------------------------------------------------------------
@ GFB2 relay: static RGB565 layer; M4 monitor and mailbox protocol unchanged.
@ Upload staging is bounded to 32 KiB. Only M7 writes the framebuffer.
@ -----------------------------------------------------------------------------
.equ CAP_STAGE_SIZE, 32768
.equ CAP_TIMEOUT_MS, 5000

.global capture_poll
.type capture_poll, %function
.thumb_func
capture_poll:
    push    {r4-r8, lr}
    ldr     r0, =capture_ready
    ldr     r0, [r0]
    cmp     r0, #0
    beq     .Lpoll_exit
    ldr     r4, =_SerialUSB
    mov     r0, r4
    bl      _ZN7arduino9USBSerial9availableEv
    cmp     r0, #0
    ble     .Lpoll_exit
    mov     r0, r4
    bl      _ZN7arduino9USBSerial4readEv
    cmp     r0, #83                 @ S
    beq     .Lpoll_start
    mov     r5, r0
    ldr     r0, =capture_session
    ldr     r0, [r0]
    cmp     r0, #0
    beq     .Lpoll_exit
    cmp     r5, #82                 @ R
    beq     .Lpoll_region
    cmp     r5, #87                 @ W
    beq     .Lpoll_region
    cmp     r5, #78                 @ N
    beq     .Lpoll_next
    cmp     r5, #90                 @ Z: reset/enable profiling
    beq     .Lpoll_profile_reset
    cmp     r5, #84                 @ T: read/stop profiling
    beq     .Lpoll_profile_read
    cmp     r5, #73                 @ I: invert registered RGB565 frame
    beq     .Lpoll_invert
    b       .Lpoll_exit
.Lpoll_start:
    ldr     r0, =capture_total
    movs    r1, #0
    str     r1, [r0]
    ldr     r0, =capture_session
    str     r1, [r0]
    mov     r0, r4
    ldr     r1, =capture_header
    movs    r2, #24
    bl      capture_usb_write
    cmp     r0, #24
    bne     .Lpoll_abort
    ldr     r0, =capture_session
    movs    r1, #1
    str     r1, [r0]
    b       .Lpoll_exit
.Lpoll_region:
    ldr     r0, =capture_total
    movs    r1, #0
    str     r1, [r0]
    ldr     r0, =capture_region
    movs    r1, #16
    bl      capture_usb_read
    cmp     r0, #0
    bne     .Lpoll_abort
    bl      capture_validate_region
    cmp     r0, #0
    beq     .Lpoll_bad
    mov     r6, r0                 @ validated packed byte count
    cmp     r5, #87
    bne     .Lpoll_read
    ldr     r1, =CAP_STAGE_SIZE
    cmp     r6, r1
    bhi     .Lpoll_capacity
    movs    r0, #0
    bl      capture_status
    cmp     r0, #0
    bne     .Lpoll_abort
    mov     r0, r6
    bl      capture_receive_region
    cmp     r0, #0
    bne     .Lpoll_abort
    b       .Lpoll_exit
.Lpoll_read:
    ldr     r0, =capture_offset
    movs    r1, #0
    str     r1, [r0]
    ldr     r0, =capture_total
    str     r6, [r0]
    movs    r0, #0
    bl      capture_status
    cmp     r0, #0
    bne     .Lpoll_abort
    b       .Lpoll_exit
.Lpoll_profile_reset:
    movs    r0, #0
    bl      capture_status
    cmp     r0, #0
    bne     .Lpoll_abort
    bl      capture_profile_reset
    b       .Lpoll_exit
.Lpoll_profile_read:
    ldr     r0, =capture_profile_active
    movs    r1, #0
    str     r1, [r0]
    mov     r0, r4
    ldr     r1, =capture_profile
    movs    r2, #60
    bl      _ZN7arduino9USBSerial5writeEPKhj
    cmp     r0, #60
    bne     .Lpoll_abort
    b       .Lpoll_exit
.Lpoll_invert:
    ldr     r0, =capture_total
    movs    r1, #0
    str     r1, [r0]
    bl      capture_invert
    movs    r0, #0
    bl      capture_status
    cmp     r0, #0
    bne     .Lpoll_abort
    b       .Lpoll_exit
.Lpoll_bad:
    movs    r0, #1
    bl      capture_status
    b       .Lpoll_abort
.Lpoll_capacity:
    movs    r0, #3
    bl      capture_status
    b       .Lpoll_abort
.Lpoll_next:
    ldr     r5, =capture_offset
    ldr     r6, [r5]
    ldr     r0, =capture_total
    ldr     r7, [r0]
    cmp     r6, r7
    bhs     .Lpoll_abort
    subs    r7, r7, r6
    movw    r0, #CAP_CHUNK
    cmp     r7, r0
    it      hi
    movhi   r7, r0
    mov     r0, r6
    mov     r1, r7
    bl      capture_pack_region
    cmp     r0, #0
    bne     .Lpoll_abort
    ldr     r8, =capture_packet
    mov     r0, r8
    mov     r1, r7
    bl      capture_hash
    add     r1, r8, r7
    strb    r0, [r1]
    lsrs    r0, #8
    strb    r0, [r1, #1]
    lsrs    r0, #8
    strb    r0, [r1, #2]
    lsrs    r0, #8
    strb    r0, [r1, #3]
    mov     r0, r4
    mov     r1, r8
    adds    r2, r7, #4
    bl      capture_usb_write
    adds    r1, r7, #4
    cmp     r0, r1
    bne     .Lpoll_abort
    adds    r6, r6, r7
    str     r6, [r5]
    b       .Lpoll_exit
.Lpoll_abort:
    movs    r1, #0
    ldr     r0, =capture_session
    str     r1, [r0]
    ldr     r0, =capture_total
    str     r1, [r0]
.Lpoll_exit:
    pop     {r4-r8, pc}
.size capture_poll, .-capture_poll
.ltorg

@ r0 = destination, r1 = positive length; return 0 success, 1 timeout.
@ millis() is supplied by the linked Arduino core. One timeout per packet.
.type capture_usb_read_impl, %function
.thumb_func
capture_usb_read_impl:
    push    {r4-r8, lr}
    mov     r4, r0
    mov     r5, r1
    ldr     r6, =_SerialUSB
    bl      millis
    mov     r7, r0
    ldr     r8, =CAP_TIMEOUT_MS
.Lusb_read_loop:
    bl      millis
    subs    r0, r0, r7
    cmp     r0, r8
    bhs     .Lusb_read_failed
    mov     r0, r6
    bl      _ZN7arduino9USBSerial9availableEv
    cmp     r0, #0
    ble     .Lusb_read_loop
    mov     r0, r6
    bl      _ZN7arduino9USBSerial4readEv
    cmp     r0, #0
    bmi     .Lusb_read_loop
    strb    r0, [r4], #1
    subs    r5, #1
    bne     .Lusb_read_loop
    movs    r0, #0
    pop     {r4-r8, pc}
.Lusb_read_failed:
    movs    r0, #1
    pop     {r4-r8, pc}
.size capture_usb_read_impl, .-capture_usb_read_impl
.ltorg

@ r0 = one-byte status; return 0 if complete USB write, 1 otherwise.
.type capture_status, %function
.thumb_func
capture_status:
    push    {r4, lr}
    sub     sp, #8
    strb    r0, [sp]
    ldr     r0, =_SerialUSB
    mov     r1, sp
    movs    r2, #1
    bl      capture_usb_write
    cmp     r0, #1
    ite     eq
    moveq   r0, #0
    movne   r0, #1
    add     sp, #8
    pop     {r4, pc}
.size capture_status, .-capture_status
.ltorg

@ Validate region using subtraction, so hostile coordinates cannot wrap.
@ Return packed size, or zero. The registered geometry is 480x800 or 800x480.
.type capture_validate_region, %function
.thumb_func
capture_validate_region:
    push    {r4-r8, lr}
    ldr     r0, =capture_region
    ldmia   r0, {r4-r7}             @ x, y, w, h
    ldr     r8, =capture_header
    ldr     r1, [r8, #4]
    ldr     r2, [r8, #8]
    cmp     r4, r1
    bhs     .Lregion_bad
    cmp     r5, r2
    bhs     .Lregion_bad
    cmp     r6, #0
    beq     .Lregion_bad
    cmp     r7, #0
    beq     .Lregion_bad
    subs    r1, r1, r4
    cmp     r6, r1
    bhi     .Lregion_bad
    subs    r2, r2, r5
    cmp     r7, r2
    bhi     .Lregion_bad
    ldr     r1, [r8, #20]
    mul     r0, r5, r1
    add     r0, r0, r4, lsl #1
    ldr     r1, =capture_start
    str     r0, [r1]
    lsls    r6, #1
    ldr     r1, =capture_row
    str     r6, [r1]
    mul     r0, r6, r7
    pop     {r4-r8, pc}
.Lregion_bad:
    movs    r0, #0
    pop     {r4-r8, pc}
.size capture_validate_region, .-capture_validate_region
.ltorg

@ r0 = data, r1 = byte count. Return FNV-1a in r0.
.type capture_hash_impl, %function
.thumb_func
capture_hash_impl:
    ldr     r2, =CAP_HASH_INIT
    ldr     r3, =CAP_HASH_MULT
    cbz     r1, .Lhash_done
.Lhash_byte:
    ldrb    r12, [r0], #1
    eor     r2, r2, r12
    mul     r2, r2, r3
    subs    r1, #1
    bne     .Lhash_byte
.Lhash_done:
    mov     r0, r2
    bx      lr
.size capture_hash_impl, .-capture_hash_impl
.ltorg

@ r0 = aligned 1024-byte framebuffer offset; return 0 if M4 block verified.
@ Reuses the original mailbox transport and M4 firmware unchanged.
.type capture_fetch_block_impl, %function
.thumb_func
capture_fetch_block_impl:
    push    {r4-r8, lr}
    ldr     r7, =CAP_MAILBOX
    ldr     r8, [r7, #CAP_REQUEST]
    add     r8, r8, #1
    cmp     r8, #0
    it      eq
    moveq   r8, #1
    str     r0, [r7, #CAP_OFFSET]
    add     r0, r7, #CAP_REQUEST
    movs    r1, #CAP_CACHE_LINE
    ldr     r2, =CAP_CLEAN
    bl      capture_cache
    str     r8, [r7, #CAP_REQUEST]
    add     r0, r7, #CAP_REQUEST
    movs    r1, #CAP_CACHE_LINE
    ldr     r2, =CAP_CLEAN
    bl      capture_cache
    ldr     r6, =1000000
.Lfetch_wait:
    add     r0, r7, #CAP_RESPONSE
    movs    r1, #CAP_CACHE_LINE
    ldr     r2, =CAP_INVALIDATE
    bl      capture_cache
    ldr     r0, [r7, #CAP_RESPONSE]
    cmp     r0, r8
    beq     .Lfetch_reply
    subs    r6, #1
    bne     .Lfetch_wait
    b       .Lfetch_bad
.Lfetch_reply:
    dmb     sy
    ldr     r0, [r7, #CAP_STATUS]
    cbnz    r0, .Lfetch_bad
    add     r0, r7, #CAP_PAYLOAD
    movw    r1, #1056
    ldr     r2, =CAP_INVALIDATE
    bl      capture_cache
    add     r4, r7, #CAP_PAYLOAD
    mov     r0, r4
    movw    r1, #CAP_CHUNK
    bl      capture_hash
    ldr     r1, [r4, #CAP_CHUNK]
    cmp     r0, r1
    bne     .Lfetch_bad
    movs    r0, #0
    pop     {r4-r8, pc}
.Lfetch_bad:
    movs    r0, #1
    pop     {r4-r8, pc}
.size capture_fetch_block_impl, .-capture_fetch_block_impl
.ltorg

@ r0 = packed region offset, r1 = requested bytes (1..1024).
@ Gather fragments crossing native rows or M4 block boundaries.
@ M7 never reads framebuffer data directly; source is M4 mailbox payload.
.type capture_pack_region_impl, %function
.thumb_func
capture_pack_region_impl:
    push    {r4-r11, r12, lr}
    mov     r4, r0
    mov     r5, r1
    ldr     r6, =capture_packet
    ldr     r0, =capture_start
    ldr     r7, [r0]
    ldr     r0, =capture_row
    ldr     r8, [r0]
    ldr     r0, =capture_header
    ldr     r9, [r0, #20]
    mvn     r11, #0               @ cached block offset (none)
.Lpack_fragment:
    udiv    r0, r4, r8
    mls     r1, r0, r8, r4         @ offset within packed row
    mla     r10, r0, r9, r7
    add     r10, r10, r1           @ native byte offset
    sub     r2, r8, r1             @ row remainder
    cmp     r2, r5
    it      hi
    movhi   r2, r5
    lsr     r0, r10, #10
    lsl     r0, r0, #10            @ original 1KiB aligned block
    subs    r1, r10, r0            @ in-block byte offset
    movw    r3, #CAP_CHUNK
    subs    r3, r3, r1
    cmp     r2, r3
    it      hi
    movhi   r2, r3
    cmp     r0, r11
    beq     .Lpack_cached
    mov     r11, r0
    push    {r1, r2}
    bl      capture_fetch_block
    pop     {r1, r2}
    cmp     r0, #0
    bne     .Lpack_failed
.Lpack_cached:
    ldr     r0, =(CAP_MAILBOX + CAP_PAYLOAD)
    add     r0, r0, r1
    add     r4, r4, r2
    sub     r5, r5, r2
.Lpack_copy:
    ldrb    r3, [r0], #1           @ byte access to D2 SRAM, not SDRAM
    strb    r3, [r6], #1
    subs    r2, #1
    bne     .Lpack_copy
    cmp     r5, #0
    bne     .Lpack_fragment
    movs    r0, #0
    pop     {r4-r11, r12, pc}
.Lpack_failed:
    movs    r0, #1
    pop     {r4-r11, r12, pc}
.size capture_pack_region_impl, .-capture_pack_region_impl
.ltorg

@ r0 = validated byte count <= CAP_STAGE_SIZE.
@ Check each packet; commit nothing until all checksums pass.
.type capture_receive_region, %function
.thumb_func
capture_receive_region:
    push    {r4-r8, lr}
    mov     r4, r0
    ldr     r5, =capture_stage
    mov     r6, r5
.Lreceive_block:
    movw    r7, #CAP_CHUNK
    cmp     r4, r7
    it      lo
    movlo   r7, r4
    mov     r0, r6
    adds    r1, r7, #4
    bl      capture_usb_read
    cmp     r0, #0
    bne     .Lreceive_failed
    mov     r0, r6
    mov     r1, r7
    bl      capture_hash
    add     r1, r6, r7
    ldrb    r2, [r1]
    ldrb    r3, [r1, #1]
    orr     r2, r2, r3, lsl #8
    ldrb    r3, [r1, #2]
    orr     r2, r2, r3, lsl #16
    ldrb    r3, [r1, #3]
    orr     r2, r2, r3, lsl #24
    cmp     r0, r2
    bne     .Lreceive_checksum
    adds    r6, r6, r7             @ next packet overwrites previous checksum
    subs    r4, r4, r7
    bne     .Lreceive_ack
    bl      capture_commit_region
.Lreceive_ack:
    movs    r0, #0
    bl      capture_status
    cmp     r0, #0
    bne     .Lreceive_failed
    cmp     r4, #0
    bne     .Lreceive_block
    movs    r0, #0
    pop     {r4-r8, pc}
.Lreceive_checksum:
    movs    r0, #2
    bl      capture_status
.Lreceive_failed:
    movs    r0, #1
    pop     {r4-r8, pc}
.size capture_receive_region, .-capture_receive_region
.ltorg

@ Commit verified packed RGB565 bytes using the M7 renderer's halfword stores.
@ Renderer is static and no other framebuffer writer runs in this example.
@ Clean cache before acknowledging, so M4 readback sees committed values.
.type capture_commit_region_impl, %function
.thumb_func
capture_commit_region_impl:
    push    {r4-r8, lr}
    ldr     r4, =capture_stage
    ldr     r0, =CAP_MAILBOX
    ldr     r5, [r0, #CAP_FB]
    ldr     r0, =capture_start
    ldr     r0, [r0]
    add     r5, r5, r0
    ldr     r0, =capture_row
    ldr     r6, [r0]
    ldr     r0, =capture_region
    ldr     r7, [r0, #12]
    ldr     r0, =capture_header
    ldr     r8, [r0, #20]
.Lcommit_row:
    mov     r0, r5
    mov     r1, r6
.Lcommit_pixel:
    ldrh    r2, [r4], #2
    strh    r2, [r0], #2
    subs    r1, #2
    bne     .Lcommit_pixel
    add     r5, r5, r8
    subs    r7, #1
    bne     .Lcommit_row
    ldr     r0, =CAP_MAILBOX
    ldr     r0, [r0, #CAP_FB]
    ldr     r1, =CAP_FRAME
    adds    r1, r1, r0
    adds    r1, #31
    bic     r1, r1, #31
    bic     r0, r0, #31
    subs    r1, r1, r0
    ldr     r2, =CAP_CLEAN
    bl      capture_cache
    pop     {r4-r8, pc}
.size capture_commit_region_impl, .-capture_commit_region_impl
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


@ -----------------------------------------------------------------------------
@ Optional M7 timing. micros() is the Arduino core's monotonic 32-bit
@ microsecond clock; unsigned subtraction handles individual wraparound.
@ Z resets/enables the counters, T snapshots/disables them. Calls are
@ nested: mailbox includes its verification hash, pack includes mailbox.
@ Do not sum overlapping durations. Inactive wrappers tail-branch.
@ -----------------------------------------------------------------------------
.type capture_profile_reset, %function
.thumb_func
capture_profile_reset:
    ldr     r0, =capture_profile
    ldr     r1, =0x31544647         @ "GFT1"
    str     r1, [r0], #4
    movs    r1, #0
    movs    r2, #14
.Lprofile_zero:
    str     r1, [r0], #4
    subs    r2, #1
    bne     .Lprofile_zero
    ldr     r0, =capture_profile_active
    movs    r1, #1
    str     r1, [r0]
    bx      lr
.size capture_profile_reset, .-capture_profile_reset
.ltorg

.macro PROFILE_WRAP name, target, index
.type \name, %function
.thumb_func
\name:
    ldr     r12, =capture_profile_active
    ldr     r12, [r12]
    cmp     r12, #0
    bne     1f
    b.w     \target
1:
    push    {r4-r8, lr}
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2
    bl      micros
    mov     r7, r0
    mov     r0, r4
    mov     r1, r5
    mov     r2, r6
    bl      \target
    mov     r8, r0
    bl      micros
    subs    r0, r0, r7
    ldr     r1, =(capture_profile + 4 + 8 * \index)
    ldr     r2, [r1]
    adds    r2, r2, r0
    str     r2, [r1]
    ldr     r2, [r1, #4]
    adds    r2, #1
    str     r2, [r1, #4]
    mov     r0, r8
    pop     {r4-r8, pc}
.size \name, .-\name
.ltorg
.endm

PROFILE_WRAP capture_usb_read, capture_usb_read_impl, 0
PROFILE_WRAP capture_usb_write, _ZN7arduino9USBSerial5writeEPKhj, 1
PROFILE_WRAP capture_fetch_block, capture_fetch_block_impl, 2
PROFILE_WRAP capture_pack_region, capture_pack_region_impl, 3
PROFILE_WRAP capture_hash, capture_hash_impl, 4
PROFILE_WRAP capture_commit_region, capture_commit_region_impl, 5
PROFILE_WRAP capture_invert, capture_invert_impl, 6

@ Invert only the registered static RGB565 framebuffer. Word-wide
@ read/modify/write complements two pixels. D-cache is cleaned before ACK.
.type capture_invert_impl, %function
.thumb_func
capture_invert_impl:
    push    {r4-r6, lr}
    ldr     r0, =CAP_MAILBOX
    ldr     r4, [r0, #CAP_FB]
    ldr     r5, =CAP_FRAME
    mov     r0, r4
    add     r6, r4, r5
.Linvert_word:
    ldr     r1, [r0]
    mvn     r1, r1
    str     r1, [r0], #4
    cmp     r0, r6
    blo     .Linvert_word
    adds    r1, r6, #31
    bic     r1, r1, #31
    bic     r0, r4, #31
    subs    r1, r1, r0
    ldr     r2, =CAP_CLEAN
    bl      capture_cache
    movs    r0, #0
    pop     {r4-r6, pc}
.size capture_invert_impl, .-capture_invert_impl
.ltorg

