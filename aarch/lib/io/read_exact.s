// =============================================================================
// Project:      asm-linux-maintenance
// File:         read_exact.s
// Description:  Fill a fixed-size record from a Linux descriptor.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .section .text
    .p2align 2

// read_exact takes descriptor w0, writable destination x1 and length x2.
// Return zero on success, one on early EOF or negative errno in x0.
// x1 and x2 describe the unfilled suffix. Clobber x0-x3, x8 and NZCV.
    .global read_exact
    .type   read_exact, %function
read_exact:
    cbz     x2, .Lok
    mov     w3, w0
.Lread:
    mov     w0, w3
    mov     x8, #SYS_READ
    svc     #0
    cmn     x0, #EINTR
    b.eq    .Lread
    tbnz    x0, #63, .Lreturn
    cbz     x0, .Leof
    add     x1, x1, x0
    subs    x2, x2, x0
    b.ne    .Lread
.Lok:
    mov     x0, xzr
.Lreturn:
    ret
.Leof:
    mov     x0, #1
    ret
    .size   read_exact, .-read_exact

    .section .note.GNU-stack,"",%progbits
