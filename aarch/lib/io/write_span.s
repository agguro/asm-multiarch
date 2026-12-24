// =============================================================================
// Project:      asm-linux-maintenance
// File:         write_span.s
// Description:  Drain a Linux byte span across interruptions and short writes.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .equ    EIO, 5
    .section .text
    .p2align 2

// write_span takes descriptor w0, readable bytes x1, count x2 <= SSIZE_MAX.
// Return full count or negative errno in x0. A prefix can precede an error.
// Zero length permits null and skips write. SIGPIPE policy is unchanged.
// Clobbers x0-x4, x8 and NZCV. Linux svc preserves the saved fd and count.
    .global write_span
    .type   write_span, %function
write_span:
    mov     w3, w0
    mov     x4, x2
    cbz     x2, .Ldone
.Lwrite:
    mov     w0, w3
    mov     x8, #SYS_WRITE
    svc     #0
    cmn     x0, #EINTR
    b.eq    .Lwrite
    tbnz    x0, #63, .Lreturn
    cbz     x0, .Lstalled
    add     x1, x1, x0
    subs    x2, x2, x0
    b.ne    .Lwrite
.Ldone:
    mov     x0, x4
.Lreturn:
    ret
.Lstalled:
    mov     x0, #-EIO               // Avoid looping without progress
    ret
    .size   write_span, .-write_span

    .section .note.GNU-stack,"",%progbits
