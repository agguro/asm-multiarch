// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Copy a sized file bytewise and report Linux errno in hexadecimal.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux/file.inc"
    .include "linux.inc"
    .equ    NIBBLES, 16

    .section .rodata
.Lusage:
    .ascii  "usage: readfile filename\n"
    .equ    USAGE_LEN, . - .Lusage
.Lmessage:
    .ascii  "The program terminated with error: 0x"
    .equ    MESSAGE_LEN, . - .Lmessage
.Lnewline:
    .byte   10

    .section .bss
    .balign 8
.Lstat:
    .skip   STAT_BYTES
.Lbyte:
    .skip   1
.Lhex:
    .skip   NIBBLES + 1

    .section .text
    .p2align 2
// Linux initial stack, one path argument. Keep the descriptor in x19
// and remaining snapshot length in x20. Exit 2 for usage, 1 for I/O
// failure or 0 after a successful copy.
    .global _start
    .type   _start, %function
_start:
    ldr     x9, [sp]
    cmp     x9, #2
    b.ne    .Lusage_error
    mov     x0, #AT_FDCWD
    ldr     x1, [sp, #16]
    mov     x2, #O_CLOEXEC
    mov     x3, #0
    mov     x8, #SYS_OPENAT
    svc     #0
    tbnz    x0, #63, .Lreport
    mov     x19, x0
    adr     x1, .Lstat
    mov     x8, #SYS_FSTAT
    svc     #0
    tbnz    x0, #63, .Lcleanup
    adr     x9, .Lstat
    ldr     x20, [x9, #STAT_SIZE]
    cmp     x20, #0
    b.le    .Lclose
.Lread:
    mov     x0, x19
    adr     x1, .Lbyte
    mov     x2, #1
    mov     x8, #SYS_READ
    svc     #0
    cmn     x0, #EINTR
    b.eq    .Lread
    tbnz    x0, #63, .Lcleanup
    cbz     x0, .Lclose             // File shrank after the size snapshot
    mov     w0, #STDOUT
    bl      write_span
    tbnz    x0, #63, .Lcleanup
    subs    x20, x20, #1
    b.ne    .Lread
    mov     w0, #STDOUT
    adr     x1, .Lnewline
    mov     x2, #1
    bl      write_span
    tbnz    x0, #63, .Lcleanup
.Lclose:
    mov     x0, x19
    mov     x8, #SYS_CLOSE
    svc     #0
    tbnz    x0, #63, .Lreport
    b       .Lexit
.Lusage_error:
    mov     w0, #STDOUT
    adr     x1, .Lusage
    mov     x2, #USAGE_LEN
    bl      write_span
    mov     w0, #2
    b       .Lexit
.Lcleanup:
    mov     x21, x0                 // Preserve the first failure across close
    mov     x0, x19
    mov     x8, #SYS_CLOSE
    svc     #0
    mov     x0, x21
.Lreport:
    neg     x21, x0
    mov     w0, #STDOUT
    adr     x1, .Lmessage
    mov     x2, #MESSAGE_LEN
    bl      write_span
    adr     x1, .Lhex
    mov     x2, #0
    mov     w9, #NIBBLES
.Ldigit:
    .if     ARCHIVE
    mov     w10, #0
    .rept   4
    adds    x21, x21, x21           // Shift one source bit through carry
    adc     w10, w10, w10
    .endr
    .else
    ror     x21, x21, #60
    and     w10, w21, #15
    .endif
    cbnz    x2, .Lencode
    cbz     w10, .Lnext
.Lencode:
    add     w11, w10, #7
    cmp     w10, #9
    csel    w10, w11, w10, hi
    add     w10, w10, #'0'
    strb    w10, [x1, x2]
    add     x2, x2, #1
.Lnext:
    subs    w9, w9, #1
    b.ne    .Ldigit
    mov     w10, #10
    strb    w10, [x1, x2]
    add     x2, x2, #1
    mov     w0, #STDOUT
    bl      write_span
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
