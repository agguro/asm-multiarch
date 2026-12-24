// =============================================================================
// Project:      asm-linux-maintenance
// File:         probe.s
// Description:  Compare complete guarded windows with a bytewise snapshot.
// Architecture: AArch64 | Armv8-A little-endian Linux process entry
// =============================================================================

    .include "linux.inc"
    .equ    SYS_MPROTECT, 226
    .equ    REGION, 65536
    .equ    WINDOW, 512
    .equ    AT_HWCAP, 16
    .equ    HWCAP_ASIMD, 2

    .section .bss
    .balign REGION
snapshot:
    .skip   WINDOW
reference:
    .skip   WINDOW
    .balign REGION
    .skip   REGION-WINDOW
actual:
    .skip   WINDOW
guard:
    .skip   REGION

    .section .text
    .p2align 2

// Run all entries against both threshold settings. Use x19-x21 as
// window bases, x22-x24 as offsets and count, x25 as the function.
// Read auxv before ASIMD use. Exit 77 if unavailable, 1 on mismatch,
// 2 if the inaccessible region could not be established, else zero.
    .global _start
    .type   _start, %function
_start:
    ldr     x1, [sp]
    add     x2, sp, #16
    add     x2, x2, x1, lsl #3
.Lenv:
    ldr     x3, [x2], #8
    cbnz    x3, .Lenv
.Laux:
    ldp     x3, x4, [x2], #16
    cbz     x3, .Lunsupported
    cmp     x3, #AT_HWCAP
    b.ne    .Laux
    tst     x4, #HWCAP_ASIMD
    b.eq    .Lunsupported
    adr     x0, guard
    mov     x1, #REGION
    mov     x2, #0
    mov     x8, #SYS_MPROTECT
    svc     #0
    cbnz    x0, .Lerror
    adr     x19, snapshot
    adr     x20, reference
    adr     x21, actual
    mov     x29, sp
    mov     x1, #0
    mov     w2, #19
.Lpattern:
    add     w2, w2, w2, lsl #4
    add     w2, w2, #13
    eor     w3, w2, w2, lsr #11
    strb    w3, [x19, x1]
    add     x1, x1, #1
    cmp     x1, #WINDOW
    b.lo    .Lpattern
    mov     x26, #4194304
.Lpolicy:
    adr     x0, _CacheBypassLimit
    str     x26, [x0]
    .irp    fn, _memcpy, memcpy_ext, memcpy_tbl, memcpy_merge
    adr     x25, \fn
    mov     x27, #0
    bl      .Lsweep
    mov     x27, #1
    bl      .Lsweep
    .endr
    .irp    fn, _memmove, memmove_ext, memmove_tbl, memmove_merge
    adr     x25, \fn
    mov     x27, #2
    bl      .Lsweep
    mov     x27, #3
    bl      .Lsweep
    mov     x27, #4
    bl      .Lsweep
    .endr
    .irp    fn, _memset, memset_neon, memset_stream
    adr     x25, \fn
    mov     x27, #5
    bl      .Lsweep
    .endr
    cbz     x26, .Lsuccess
    mov     x26, #0
    b       .Lpolicy
.Lsuccess:
    mov     x0, #0
    b       .Lexit
.Lunsupported:
    mov     x0, #77
    b       .Lexit
.Lerror:
    mov     x0, #2
    b       .Lexit
.Lfail:
    mov     x0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0

// Private loop. x27 selects the source or destination beside the guard.
// The callee must preserve x19-x29 including x28 holding the return PC.
.Lsweep:
    mov     x28, x30
    mov     x24, #0
.Llength:
    mov     x22, #1
.Ldest:
    mov     x23, #1
.Lsource:
    mov     x0, #0
.Lreset:
    ldr     x1, [x19, x0]
    str     x1, [x20, x0]
    str     x1, [x21, x0]
    add     x0, x0, #8
    cmp     x0, #WINDOW
    b.lo    .Lreset
    add     x4, x22, #304
    add     x5, x23, #304
    cmp     x27, #0
    csel    x4, x4, x22, eq
    csel    x5, x23, x5, eq
    // Mode 2 covers equality and short distances. Modes 3 and 4
    // separate starts by 49..79 bytes to exercise longer overlaps.
    cmp     x27, #2
    b.lo    .Laddresses
    add     x4, x22, #304
    cmp     x27, #3
    b.ne    .Lother
    sub     x5, x5, #64
.Lother:
    cmp     x27, #4
    b.ne    .Laddresses
    sub     x4, x4, #64
.Laddresses:
    add     x0, x21, x4
    add     x1, x21, x5
    add     x6, x20, x4
    add     x7, x19, x5
    mov     x2, #0
    cmp     x27, #5
    b.ne    .Lcopy
    mov     w1, #0xff11
    mul     w1, w1, w23             // Include high bits outside the byte.
    cbz     x24, .Lcall
.Lfill:
    strb    w1, [x6, x2]
    add     x2, x2, #1
    cmp     x2, x24
    b.lo    .Lfill
    b       .Lcall
.Lcopy:
    cbz     x24, .Lcall
.Lbyte:
    ldrb    w8, [x7, x2]
    strb    w8, [x6, x2]
    add     x2, x2, #1
    cmp     x2, x24
    b.lo    .Lbyte
.Lcall:
    str     x0, [sp, #-16]!
    blr     x25
    ldr     x3, [sp], #16
    cmp     x0, x3
    b.ne    .Lfail
    cmp     sp, x29
    b.ne    .Lfail
    mov     x0, #0
.Lcompare:
    ldr     x1, [x20, x0]
    ldr     x2, [x21, x0]
    cmp     x1, x2
    b.ne    .Lfail
    add     x0, x0, #8
    cmp     x0, #WINDOW
    b.lo    .Lcompare
    add     x23, x23, #1
    cmp     x23, #16
    b.ls    .Lsource
    add     x22, x22, #1
    cmp     x22, #16
    b.ls    .Ldest
    add     x24, x24, #1
    cmp     x24, #192
    b.ls    .Llength
    ret     x28
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
