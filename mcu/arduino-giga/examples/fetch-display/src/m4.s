@ ============================================================
@ SPDX-License-Identifier: Apache-2.0
@ Cortex-M4: read a validated static framebuffer, one block
@ per request. Never write SDRAM or touch LCD/USB registers.
@ ============================================================
.include "include/cortex.m4.inc"
.include "include/capture.inc"

.section .text.main, "ax", %progbits
.global main
.type main, %function
.thumb_func
main:
.ifdef LOGO_CAPTURE
    ldr     r4, =CAP_MAILBOX
    ldr     r0, [r4]
    ldr     r1, =CAP_MAGIC
    cmp     r0, r1
    bne     .Lidle
    dmb     sy
    ldr     r5, [r4, #CAP_FB]
    ldr     r0, [r4, #CAP_BYTES]
    ldr     r1, =CAP_FRAME
    cmp     r0, r1
    bne     .Lidle
    @ Accept only the two known native geometries and SDRAM windows.
    ldr     r0, [r4, #CAP_WIDTH]
    ldr     r1, [r4, #CAP_HEIGHT]
    cmp     r0, #480
    bne     .Llandscape
    cmp     r1, #800
    bne     .Lidle
    b       .Lgeometry_ok
.Llandscape:
    cmp     r0, #800
    bne     .Lidle
    cmp     r1, #480
    bne     .Lidle
.Lgeometry_ok:
    tst     r5, #3
    bne     .Lidle
    ldr     r0, =CAP_FRAME
    adds    r2, r5, r0
    bcs     .Lidle
    ldr     r0, =0x60000000
    ldr     r1, =0x60800000
    cmp     r5, r0
    blo     .Lidle
    cmp     r5, r1
    blo     .Lend
    ldr     r0, =0xc0000000
    ldr     r1, =0xc0800000
    cmp     r5, r0
    blo     .Lidle
    cmp     r5, r1
    bhs     .Lidle
.Lend:
    cmp     r2, r1
    bhi     .Lidle
    movs    r6, #0                   @ last completed sequence
.Lwait:
    ldr     r7, [r4, #CAP_REQUEST]
    cmp     r7, r6
    beq     .Lwait
    dmb     sy
    ldr     r0, [r4, #CAP_OFFSET]
    ldr     r1, =(CAP_FRAME - CAP_CHUNK)
    cmp     r0, r1
    bhi     .Lbad
    lsls    r1, r0, #22              @ offset modulo 1024
    bne     .Lbad
    add     r0, r5, r0
    add     r1, r4, #CAP_PAYLOAD
    movw    r2, #CAP_CHUNK
    ldr     r8, =CAP_HASH_INIT
    ldr     r9, =CAP_HASH_MULT
.ifndef CAPTURE_READ_BITS
    .equ CAPTURE_READ_BITS, 32
.endif
.if CAPTURE_READ_BITS == 8
    @ Original byte-read baseline (preserve the exact copy loop).
.Lcopy:
    ldrb    r3, [r0], #1
    strb    r3, [r1], #1
    eor     r8, r8, r3
    mul     r8, r8, r9
    subs    r2, #1
    bne     .Lcopy
.elseif CAPTURE_READ_BITS == 16
    @ Read aligned halfwords from SDRAM. Keep the mailbox byte stores
    @ and FNV-1a byte order identical to the baseline.
.Lcopy:
    ldrh    r3, [r0], #2
    uxtb    r10, r3
    strb    r10, [r1], #1
    eor     r8, r8, r10
    mul     r8, r8, r9
    lsrs    r3, r3, #8
    strb    r3, [r1], #1
    eor     r8, r8, r3
    mul     r8, r8, r9
    subs    r2, #2
    bne     .Lcopy
.elseif CAPTURE_READ_BITS == 32
    @ Read aligned words; unpack the little-endian bytes in registers.
    @ No byte/halfword source reads in this variant.
.Lcopy:
    ldr     r3, [r0], #4
    .rept 3
        uxtb    r10, r3
        strb    r10, [r1], #1
        eor     r8, r8, r10
        mul     r8, r8, r9
        lsrs    r3, r3, #8
    .endr
    strb    r3, [r1], #1
    eor     r8, r8, r3
    mul     r8, r8, r9
    subs    r2, #4
    bne     .Lcopy
.else
    .error "CAPTURE_READ_BITS must be 8, 16 or 32"
.endif
    str     r8, [r1]                 @ FNV-1a of M4-copied bytes
    movs    r0, #0
    b       .Lpublish
.Lbad:
    movs    r0, #1
.Lpublish:
    str     r0, [r4, #CAP_STATUS]
    dmb     sy
    str     r7, [r4, #CAP_RESPONSE]
    dsb     sy
    mov     r6, r7
    b       .Lwait
.Lidle:
    wfi
    b       .Lidle
.else
    bx      lr
.endif
.size main, .-main
.ltorg
