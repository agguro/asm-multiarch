// =============================================================================
// Project:      asm-linux-maintenance
// File:         probe.s
// Description:  Check two synthetic environment entries and report argv.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .rodata
display:
    .asciz  "DISPLAY=:0"
search:
    .asciz  "PATH=/usr/bin"

    .include "linux.inc"
    .section .text
    .p2align 2

// Compare one environment string up to and including the terminating NUL.
    .macro  expect offset, value
    ldr     x0, [sp, #\offset]
    cbz     x0, .Lbad
    adr     x1, \value
.Lbyte\@:
    ldrb    w2, [x0], #1
    ldrb    w3, [x1], #1
    cmp     w2, w3
    b.ne    .Lbad
    cbnz    w2, .Lbyte\@
    .endm

// Linux entry. For argc 2, envp begins four slots above sp.
// Return 1 on malformed input or write failure and zero otherwise.
    .global _start
    .type   _start, %function
_start:
    ldr     x0, [sp]
    cmp     x0, #2
    b.ne    .Lbad
    // QEMU user mode can reverse envp. Check both complete entries.
    ldr     x0, [sp, #32]
    cbz     x0, .Lbad
    ldrb    w0, [x0]
    cmp     w0, #'P'
    b.eq    .Lpath_first
    expect  32, display
    expect  40, search
    b       .Lend_env
.Lpath_first:
    expect  32, search
    expect  40, display
.Lend_env:
    ldr     x0, [sp, #48]
    cbnz    x0, .Lbad
    mov     x19, #1
.Larg:
    ldr     x1, [sp, x19, lsl #3]
    mov     x2, #0
.Lscan:
    ldrb    w3, [x1, x2]
    add     x2, x2, #1              // Include the NUL to show boundaries
    cbnz    w3, .Lscan
    mov     x0, #STDOUT
    bl      write_span
    tbnz    x0, #63, .Lbad
    add     x19, x19, #1
    cmp     x19, #3
    b.lo    .Larg
    mov     x0, #0
    b       .Lexit
.Lbad:
    mov     x0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
