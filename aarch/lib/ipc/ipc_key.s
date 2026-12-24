// =============================================================================
// Project:      asm-linux-maintenance
// File:         ipc_key.s
// Description:  Compute a System V IPC key from file metadata and a project byte.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================
// Source http://beej.us/guide/bgipc/output/html/multipage/mq.html

    .equ    SYS_OPENAT, 56
    .equ    SYS_CLOSE, 57
    .equ    SYS_FSTAT, 80
    .equ    O_PATH, 0x200000
    .equ    AT_FDCWD, -100
    .equ    STAT_SIZE, 128
    .section .text
    .p2align 2

// ipc_key takes a terminated path x0 and nonzero project byte w1.
// Return a zero-extended 32-bit key or negative errno in x0.
// Clobber x0-x6, x8 and flags. Reserve one kernel stat on the stack.
    .global ipc_key
    .type   ipc_key, %function
ipc_key:
    .cfi_startproc
    lsl     w4, w1, #24
    mov     x1, x0
    mov     x0, #AT_FDCWD
    mov     x2, #O_PATH
    mov     x3, xzr
    mov     x8, #SYS_OPENAT
    svc     #0
    tbnz    x0, #63, .Lreturn
    mov     w5, w0
    sub     sp, sp, #STAT_SIZE
    .cfi_def_cfa_offset STAT_SIZE
    mov     x1, sp
    mov     x8, #SYS_FSTAT
    svc     #0
    mov     x6, x0
    mov     w0, w5
    mov     x8, #SYS_CLOSE
    svc     #0
    mov     x0, x6
    cbnz    x0, .Ldone
    ldrb    w1, [sp]                // Low eight bits of st_dev
    ldrh    w0, [sp, #8]            // Low sixteen bits of st_ino
    orr     w0, w0, w1, lsl #16
    orr     w0, w0, w4
.Ldone:
    add     sp, sp, #STAT_SIZE
    .cfi_def_cfa_offset 0
.Lreturn:
    ret
    .cfi_endproc
    .size   ipc_key, .-ipc_key

    .section .note.GNU-stack,"",%progbits
