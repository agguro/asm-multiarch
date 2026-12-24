// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Demonstrate blocking FIFO peers and decimal byte counts.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================
// Source http://beej.us/guide/bgipc/output/html/multipage/fifos.html

    .include "linux.inc"
    .equ    SYS_MKNODAT, 33
    .equ    SYS_UNLINKAT, 35
    .equ    SYS_OPENAT, 56
    .equ    SYS_CLOSE, 57
    .equ    SYS_FSTATAT, 79
    .equ    AT_FDCWD, -100
    .equ    AT_SYMLINK_NOFOLLOW, 256
    .equ    EEXIST, 17
    .equ    fifo_mode, 010600
    .equ    nofollow, 0x8000
    .equ    capacity, 300

    .section .rodata
filename:
    .asciz  "fifo-buffer"
waiting:
    .ifdef  speaker
    .ascii  "waiting for readers...\n"
    .else
    .ascii  "waiting for writers...\n"
    .endif
    .equ    waiting_len, .-waiting
connected:
    .ifdef  speaker
    .ascii  "got a reader--type some stuff\n"
    .else
    .ascii  "got a writer\n"
    .endif
    .equ    connected_len, .-connected
prefix:
    .ifdef  speaker
    .ascii  "speak: wrote "
    .else
    .ascii  "tick: read "
    .endif
    .equ    prefix_len, .-prefix
suffix:
    .ifdef  speaker
    .ascii  " bytes\n"
    .else
    .ascii  " bytes: \""
    .endif
    .equ    suffix_len, .-suffix
ending:
    .ascii  "\"\n"
    .equ    ending_len, .-ending

    .section .bss
metadata:
    .skip   128
buffer:
    .skip   capacity
digits:
    .skip   3

    .macro  output label, length
    adr     x1, \label
    mov     x2, \length
    mov     w0, #STDOUT
    bl      write_span
    tbnz    x0, #63, .Lbad
    .endm

    .section .text
    .p2align 2
// Linux entry. Use only a trusted private directory. Keep creator flag
// in w19, descriptor in w20, byte count in x21 and full-chunk flag in w22.
    .global _start
    .type   _start, %function
_start:
    mov     w19, wzr
    mov     x0, #AT_FDCWD
    adr     x1, filename
    mov     w2, #fifo_mode
    mov     x3, xzr
    mov     x8, #SYS_MKNODAT
    svc     #0
    cbz     x0, .Lcreated
    cmn     x0, #EEXIST
    b.ne    .Lbad
    mov     x0, #AT_FDCWD
    adr     x1, filename
    adr     x2, metadata
    mov     x3, #AT_SYMLINK_NOFOLLOW
    mov     x8, #SYS_FSTATAT
    svc     #0
    cbnz    x0, .Lbad
    ldr     w0, metadata+16         // AArch64 Linux stat.st_mode
    and     w0, w0, #0170000
    cmp     w0, #010000
    b.ne    .Lbad
    b       .Lopen
.Lcreated:
    mov     w19, #1
.Lopen:
    output  waiting, #waiting_len
    mov     x0, #AT_FDCWD
    adr     x1, filename
    .ifdef  speaker
    mov     w2, #nofollow+1
    .else
    mov     w2, #nofollow
    .endif
    mov     x3, xzr
    mov     x8, #SYS_OPENAT
    svc     #0
    tbnz    x0, #63, .Lbad
    mov     w20, w0
    output  connected, #connected_len
    mov     w22, wzr
    adr     x23, buffer
.Lnext:
    .ifdef  speaker
    mov     x21, xzr
.Linput:
    mov     w0, #STDIN
    add     x1, x23, x21
    mov     x2, #1
    mov     x8, #SYS_READ
    svc     #0
    cmn     x0, #EINTR
    b.eq    .Linput
    tbnz    x0, #63, .Lbad
    cbz     x0, .Lsend
    ldrb    w0, [x1]
    cmp     w0, #10
    b.ne    .Ltake
    cbz     w22, .Lsend
    mov     w22, wzr                // LF after a full chunk ends that line
    b       .Linput
.Ltake:
    mov     w22, wzr
    add     x21, x21, #1
    cmp     x21, #capacity
    b.lo    .Linput
    mov     w22, #1
.Lsend:
    cbz     x21, .Ldone
    mov     w0, w20
    mov     x1, x23
    mov     x2, x21
    bl      write_span
    tbnz    x0, #63, .Lbad
    .else
    mov     w0, w20
    mov     x1, x23
    mov     x2, #capacity
    mov     x8, #SYS_READ
    svc     #0
    cmn     x0, #EINTR
    b.eq    .Lnext
    tbnz    x0, #63, .Lbad
    mov     x21, x0
    .endif
    output  prefix, #prefix_len
    // Always perform three divisions. Keep at least the units digit.
    mov     w0, w21
    adr     x1, digits+3
    mov     w2, #3
    mov     w3, #10
.Ldivide:
    udiv    w4, w0, w3
    msub    w5, w4, w3, w0
    add     w5, w5, #'0'
    strb    w5, [x1, #-1]!
    mov     w0, w4
    subs    w2, w2, #1
    b.ne    .Ldivide
    mov     x2, #3
.Lskip:
    ldrb    w0, [x1]
    cmp     w0, #'0'
    b.ne    .Lprint
    add     x1, x1, #1
    sub     x2, x2, #1
    cmp     x2, #1
    b.hi    .Lskip
.Lprint:
    mov     w0, #STDOUT
    bl      write_span
    tbnz    x0, #63, .Lbad
    output  suffix, #suffix_len
    .ifndef speaker
    output  buffer, x21
    output  ending, #ending_len
    cbz     x21, .Ldone
    .endif
    b       .Lnext
.Ldone:
    mov     w0, w20
    mov     x8, #SYS_CLOSE
    svc     #0
    cbnz    x0, .Lbad
    mov     w21, wzr
    b       .Lcleanup
.Lbad:
    mov     w21, #1
.Lcleanup:
    cbz     w19, .Lexit
    mov     x0, #AT_FDCWD
    adr     x1, filename
    mov     x2, xzr
    mov     x8, #SYS_UNLINKAT
    svc     #0
    cbz     x0, .Lexit
    mov     w21, #1
.Lexit:
    mov     w0, w21
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
