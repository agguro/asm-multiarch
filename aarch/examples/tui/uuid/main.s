// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Format timestamp-derived nibbles in five UUID-style groups.
// Memory Layout: Archive uses 32 bytes and ten 16-byte iovecs. Subtree uses
//                36 printable bytes followed by LF and a NUL terminator.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .equ    SYS_WRITEV, 66
    .equ    DIGITS, 32
    .equ    GROUPS, 5
    .equ    LINE_LEN, DIGITS + GROUPS

    .section .rodata
.Lsizes:
    .byte   8, 4, 4, 4, 12
.Ldash:
    .byte   45
.Llf:
    .byte   10

    .section .bss
    .if     ARCHIVE
    .balign 8
.Lvectors:
    .skip   GROUPS * 32
.Ldigits:
    .skip   DIGITS
    .else
    .section .data
.Ldigits:
    .skip   8
    .byte   45
    .skip   4
    .byte   45
    .skip   4
    .byte   45
    .skip   4
    .byte   45
    .skip   12
    .byte   10, 0
    .endif

    .section .text
    .p2align 2
// Linux entry, no input. Requires a user-readable virtual timer.
// Exit 1 for failed or short output. Counter samples may repeat.
    .global _start
    .type   _start, %function
_start:
    adr     x19, .Ldigits
    adr     x20, .Lsizes
    mov     w21, #GROUPS
    .if     ARCHIVE
    mov     w22, #DIGITS
    .else
.Lgroup:
    ldrb    w22, [x20], #1
    .endif
.Lsample:
    mrs     x0, cntvct_el0
    .if     ARCHIVE
    mrs     x9, cntvct_el0
    bfxil   x9, x0, #0, #32         // First low half and second high half
    mov     x0, x9
    .endif
    bl      xorshift_step
    and     w0, w0, #15
    .if     ARCHIVE
    strb    w0, [x19], #1
    subs    w22, w22, #1
    b.ne    .Lsample
    adr     x19, .Ldigits
    mov     w22, #DIGITS
.Lconvert:
    ldrb    w0, [x19]
    .endif
    add     w9, w0, #('a'-10)
    add     w10, w0, #'0'
    cmp     w0, #9
    csel    w0, w9, w10, hi
    strb    w0, [x19], #1
    subs    w22, w22, #1
    .if     ARCHIVE
    b.ne    .Lconvert

    // Build pairs of data and separator iovecs at runtime for PIE.
    adr     x19, .Ldigits
    adr     x1, .Lvectors
    mov     x9, x1
    adr     x10, .Ldash
    adr     x11, .Llf
    mov     x12, #1
.Lpair:
    ldrb    w13, [x20], #1
    stp     x19, x13, [x9], #16
    add     x19, x19, x13
    subs    w21, w21, #1
    csel    x14, x11, x10, eq
    stp     x14, x12, [x9], #16
    b.ne    .Lpair
    mov     w0, #STDOUT
    mov     x2, #(2*GROUPS)
    mov     x8, #SYS_WRITEV
    svc     #0
    .else
    b.ne    .Lsample
    add     x19, x19, #1            // Step over the prefilled separator
    subs    w21, w21, #1
    b.ne    .Lgroup
    mov     w0, #STDOUT
    adr     x1, .Ldigits
    bl      print_stringz
    .endif
    cmp     x0, #LINE_LEN
    cset    w0, ne
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
