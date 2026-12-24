// =============================================================================
// Project:      asm-linux-maintenance
// File:         wait_child.s
// Description:  Reap one Linux child with the supplied wait4 selector.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .equ    SYS_WAIT4, 260
    .section .text
    .p2align 2

// wait_child takes x0=PID, zero for the current process group, or -1
// for any child. Return PID in x0 and raw status in w1, or negative errno
// and zero. Clobber x0-x4, x8 and NZCV. May block. Retry interrupted waits.
    .global wait_child
    .type   wait_child, %function
wait_child:
    .cfi_startproc
    sub     sp, sp, #16
    .cfi_def_cfa_offset 16
    mov     x4, x0                  // Linux returns errno in the argument register
.Lretry:
    mov     x0, x4
    mov     x1, sp
    mov     x2, xzr
    mov     x3, xzr
    mov     x8, #SYS_WAIT4
    svc     #0
    cmn     x0, #EINTR
    b.eq    .Lretry
    mov     w1, wzr
    tbnz    x0, #63, .Ldone
    ldr     w1, [sp]
.Ldone:
    add     sp, sp, #16
    .cfi_def_cfa_offset 0
    ret
    .cfi_endproc
    .size   wait_child, .-wait_child

    .section .note.GNU-stack,"",%progbits
