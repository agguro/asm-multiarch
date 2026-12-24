// =============================================================================
// Project:      asm-linux-maintenance
// File:         timed.inc
// Description:  Output and elapsed wall time for Agguro's 2013 math examples.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .equ    SYS_CLOCK_GETTIME, 113
    .equ    CLOCK_REALTIME, 0
    .section .bss
    .balign 8
begin_time:
    .skip   16
end_time:
    .skip   16
digits:
    .skip   39
digits_end:
    .section .rodata
point:
    .ascii  "."
    .equ    point_len, .-point

// Output and conversion use volatile registers. Keep live state in x19-x26.
    .macro  output
    mov     w0, #STDOUT
    bl      write_span
    tbnz    x0, #63, .Lerror
    .endm
    .macro  literal name
    adr     x1, \name
    mov     x2, #\name\()_len
    output
    .endm
    .macro  convert low, high=xzr
    mov     x0, \low
    mov     x1, \high
    adr     x2, digits_end
    bl      decimal128
    mov     x2, x1
    mov     x1, x0
    .endm
    .macro  number low, high=xzr
    convert \low, \high
    output
    .endm
    .macro  timestamp dest
    mov     x0, #CLOCK_REALTIME
    adr     x1, \dest
    mov     x8, #SYS_CLOCK_GETTIME
    svc     #0
    cbnz    x0, .Lerror
    .endm

// Use x27 and x28 for elapsed seconds and nanoseconds at process entry.
    .macro  duration
    adr     x0, begin_time
    ldp     x1, x2, [x0]
    adr     x0, end_time
    ldp     x27, x28, [x0]
    sub     x27, x27, x1
    subs    x28, x28, x2
    b.pl    .Lseconds
    sub     x27, x27, #1
    mov     x0, #0xca00
    movk    x0, #0x3b9a, lsl #16    // Borrow one billion nanoseconds
    add     x28, x28, x0
.Lseconds:
    tbnz    x27, #63, .Lerror       // Reject backwards wall time
    number  x27
    literal point
    convert x28
    mov     w3, #'0'
.Lpad:
    cmp     x2, #9
    b.hs    .Lfraction
    strb    w3, [x1, #-1]!
    add     x2, x2, #1
    b       .Lpad
.Lfraction:
    output
    .endm
